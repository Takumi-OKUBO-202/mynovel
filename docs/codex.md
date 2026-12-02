# Codex との受け渡し

## 方針（2026-12-02 本人指示）
**Claude のトークンを節約するため、Codex に投げられる作業はすべて Codex に投げる。** Claude に残すのは、作品の質を決める創作（企画・設定・プロット・本文）と、編集長の判断だけ。レビュアーは Codex に多く置き、改善に使う。

| Claude（sonnet） | Codex |
|---|---|
| idea-man・series-architect・setting-keeper・plotter・writer・marketer、編集長の判断と最終通読 | 反対役・審査員・レビュアー、発想の対抗案、市場と規約の監査、書籍化・コミカライズ評価、数字の診断、台帳の記録、宣伝文の審査、機械修正、画像（仕様・生成・検品）、組織の採点 |

## 呼び出し方（`scripts/codex.sh`）

```bash
scripts/codex.sh review episode 004        # 初稿をレビュアー9人で並行に読み、rv-chief が summary.md に統合
scripts/codex.sh review plot 004           # 書く前のプロットを4人で読む
scripts/codex.sh review arc 004 006        # G5 確定稿の通し読み＋プロットと全体構成（8人）
scripts/codex.sh review pitch              # G1 企画書と全体構成（9人。反対役・審査員を含む）
scripts/codex.sh review package            # G2 タイトル・あらすじ・タグ（5人）
scripts/codex.sh review opening 001 003    # G3 第1〜3話（7人）
scripts/codex.sh review offer              # G6 打診前（6人）
scripts/codex.sh review org                # 組織の採点
scripts/codex.sh run archivist review/004/archivist.md HANDOFF.md manuscript/final/004.md plot/episodes/004.md review/004/decision.md
```

- 役割の中身は `codex/roles/<役割>.md`。**依頼書を毎回書かなくてよい**（Claude のトークンを使わない）。特別な依頼の時だけ `codex/briefs/` に書いて `run` の対象に入れる。
- 前回の結果は `<フォルダ>/_old/` に退避され、1役でも失敗したら統合しない（古い GO・欠測を通過にしない）。
- 長い処理は Bash の `run_in_background` で回し、終わりの通知を待つ（ポーリングしない）。
- effort: 読者役・記録・宣伝・機械修正・画像生成は low、それ以外は medium（`effort_of` で固定）。
- 結果を Claude が読む時は **`summary.md` だけ**を読む。個別のレビューは、summary の指摘を確かめる必要がある時だけ開く。

## レビュアーを改善に使う仕組み
1. `rv-chief` は毎回 `rule-proposals.md`（今後も起きそうな型を `rules/style.md` に足す案）を書く。編集長が採否を決め、採用したものを `rules/style.md` に入れる。
2. 編集長は `decision.md` の各項目に指摘元のレビュアー名を書く。`archivist` がレビュアーごとの「指摘数・採用数」を `review/reviewer-stats.md` に記録する。
2b. 重要な修正は `media/metrics/changes.md` に「対象箇所・狙った反応・変更前の指標」を残し、1週間後に同じ指標で効果を確かめる。解消されなかった指摘は次の回で `rv-chief` が「再発」と書く。
3. 章の終わりに `review/reviewer-stats.md` を見る。**採用数だけで外さない**: 固有の指摘（他に無い指摘）・同じ指摘の重複・解消後の効果・所要時間で比べ、必須役（反対役・審査員・`rv-chief`）は維持し、通常回で重複の多い役を見直す。足りない観点があればレビュアーを足す。
4. 章の終わりに代表の1話を選び、**本人（または対象読者）が、レビューを見る前にその話を読んで気になった箇所と離脱しそうな箇所を記録**し、レビュアーの指摘と比べる。レビュアーが拾えていない型は役割ファイルに足す（`codex/roles/` に1ファイル追加し、`scripts/codex.sh` のパネルに名前を足す）。

## Codex はどうやって資料を見るか

**方法A（セッション中の標準）: ローカルのクローンをそのまま読ませる。**
Codex はこのコンテナの中で、リポジトリを作業ディレクトリにして動く（`codex exec -C <repo>`）。ファイルを直接読み、出力先に直接書く。起動時に `AGENTS.md` を自動で読む。並列で動かしてよい（同時5本が既定）。
- 作業が終わったら、編集長が結果を確認して commit / push する。Codex は push しない。
- **注意**: クラウドのセッションは使い終わると消える。新しいセッションでは `codex login --device-auth` でログインし直す（`node ~/.claude/plugins/cache/openai-codex/codex/*/scripts/codex-companion.mjs setup --json` で状態を確認）。

**方法B: Codex クラウド（chatgpt.com/codex）から GitHub を直接読む。（2026-12-02 本人が接続済み）**
Codex クラウドは GitHub の `mynovel` を直接読み、`AGENTS.md` も自動で読む。読むのは通常 **main**。成果はブランチか PR で返る。
- 使う場面: Claude Code のセッションが無い時、画像の生成をまとめて回す時。
- 回し方: 対象を main に push し、本人が Codex に貼れる依頼文をチャットに出す。依頼文は「AGENTS.md と codex/roles/<役割>.md を読み、対象 <パス> について実行。出力先 <パス> だけに書き、PR で返して」。
- 戻ってきた PR は、編集長（Claude）が中身を確かめてから取り込む。Codex の PR を本人の承認なしに main へマージしない。
