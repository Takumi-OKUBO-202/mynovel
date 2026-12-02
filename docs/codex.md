# Codex との受け渡し

## Codex はどうやって資料を見るか

**方法A（セッション中の標準）: このセッションの中で、ローカルのクローンをそのまま読ませる。**
Codex はこのコンテナの中で、`/home/user/mynovel` を作業ディレクトリにして動く。GitHub から取り寄せる必要はなく、ファイルを直接読み、依頼書の出力先に直接書く。Codex は起動時に `AGENTS.md` を自動で読むので、役割と禁止事項はそこで伝わる。

- 呼び出し: `scripts/codex-run.sh <役割> <依頼書のパス>`（役割は `editor` / `ideas` / `artist`）
- Codex の作業が終わったら、編集長が出力を確認して commit / push する。Codex は push しない。
- **注意**: クラウドのセッションは使い終わると消える。新しいセッションでは `codex login --device-auth` でログインし直す（`node ~/.claude/plugins/cache/openai-codex/codex/*/scripts/codex-companion.mjs setup --json` で状態を確認）。

**方法B: Codex クラウド（chatgpt.com/codex）から GitHub を直接読む。（2026-12-02 本人が接続済み）**
Codex クラウドは GitHub の `mynovel` を直接読み、`AGENTS.md` も自動で読む。読むのは通常 **main**。成果はブランチか PR で返る。
- 使う場面: Claude Code のセッションが無い時（ログインし直しが要らない）、画像の生成をまとめて回す時。
- 回し方: Claude が依頼書を `codex/briefs/` に置いて **main に push** し、本人が Codex に貼れる依頼文をチャットに出す。依頼文は「AGENTS.md を読み、役割『<役割>』として codex/briefs/<ファイル> を実行。出力先だけに書き、PR で返して」。
- 戻ってきた PR は、編集長（Claude）が中身を確かめてから取り込む。Codex の PR を本人の承認なしに main へマージしない。

## 依頼書の書き方（`codex/briefs/<日付>_<役割>_<対象>.md`）

```markdown
# 依頼: <役割> / <対象>
- 役割: editor | ideas | artist
- 読むファイル: （必要なものだけ。パスで列挙）
- 出力先: （書いてよいファイル。1〜数個）
- やること: （3〜5行）
- 分量: （例: 指摘は最大10件）
```

本文を依頼書に貼らない。パスで渡す。

## 役割ごとの設定（`scripts/codex-run.sh` に固定）

| 役割 | 書き込み | effort | 1回の目安 |
|---|---|---|---|
| editor | 出力先のみ | medium | 1話につき1回。3話ごとに通し読み1回 |
| ideas | 出力先のみ | medium | 企画・章の節目だけ |
| artist | `art/images/` と仕様書の生成メモ | low | 1仕様書につき1回（最大4枚） |
