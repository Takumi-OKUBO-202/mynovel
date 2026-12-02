# Codex との受け渡し

## 方針（2026-12-02 本人指示）
**Claude のトークンを節約するため、Codex に投げられる作業はすべて Codex に投げる。** Claude に残すのは、作品の質を決める創作（企画・設定・プロット・本文）と、編集長の判断だけ。レビュアーは Codex に多く置き、改善に使う。

| Claude（sonnet） | Codex |
|---|---|
| idea-man・series-architect・setting-keeper・plotter・writer、編集長の判断と最終通読 | レビュアー9人＋統合役、発想の対抗案、市場調査の監査、書籍化・コミカライズ評価、台帳の記録、宣伝文、機械修正、画像（仕様・生成・検品） |

## 呼び出し方（`scripts/codex.sh`）

```bash
scripts/codex.sh review episode 004        # 初稿をレビュアー9人で並行に読み、rv-chief が summary.md に統合
scripts/codex.sh review plot 004           # 書く前のプロットを4人で読む
scripts/codex.sh review arc 001 003        # 確定稿の通し読み（5人）
scripts/codex.sh review pitch              # 企画書と全体構成（5人＋media-mix）
scripts/codex.sh run archivist HANDOFF.md manuscript/final/004.md plot/episodes/004.md
```

- 役割の中身は `codex/roles/<役割>.md`。**依頼書を毎回書かなくてよい**（Claude のトークンを使わない）。特別な依頼の時だけ `codex/briefs/` に書いて `run` の対象に入れる。
- 長い処理は Bash の `run_in_background` で回し、終わりの通知を待つ（ポーリングしない）。
- effort: 読者役・記録・宣伝・機械修正・画像生成は low、それ以外は medium（`effort_of` で固定）。
- 結果を Claude が読む時は **`summary.md` だけ**を読む。個別のレビューは、summary の指摘を確かめる必要がある時だけ開く。

## レビュアーを改善に使う仕組み
1. `rv-chief` は毎回 `rule-proposals.md`（今後も起きそうな型を `rules/style.md` に足す案）を書く。編集長が採否を決め、採用したものを `rules/style.md` に入れる。
2. 編集長は `decision.md` の各項目に指摘元のレビュアー名を書く。`archivist` がレビュアーごとの「指摘数・採用数」を `review/reviewer-stats.md` に記録する。
3. 章の終わりに `review/reviewer-stats.md` を見て、採用の少ないレビュアーは役割ファイルを直すか外し、足りない観点があればレビュアーを足す（`codex/roles/` に1ファイル追加し、`scripts/codex.sh` のパネルに名前を足す）。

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
