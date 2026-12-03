# world/ — VRMMO の世界観・プロットを考え続ける場所

## 目的
Claude（毎時0分・30分）と Codex（毎時15分・45分）が、互いに直接やり取りせず、このフォルダを見て自分の考えを書き足す。スキル・キャラ・伏線・他作品を参考に（再現はしない）、世界観・ワクワクする設定・読者を引きつけるシステム要素を、発散と収束を繰り返して育てる。Codex が4時間に1回、まとめを HTML にして本人へ届ける。本人のフィードバックは1日1回ほど。答えを待たずに仮説で進める。

**GO は本人への推薦。採るか採らないかは本人が決める。** 定期実行の登録は、本人が前提と役割を確認してから（いまは未登録）。

## 読み方（人が見る時）
1. `digest/` の最新の HTML（4時間ごとのまとめ）
2. `questions.md`（本人への質問。仮説で進めている）
3. `board.md`（いまの局面と候補の状態）

## 置き場と書き手（1ファイル＝書き手1人）
| 場所 | 書き手 | 中身 |
|---|---|---|
| `PROTOCOL.md` | 編集長（人の確認つき） | 1枠の動き |
| `lenses.md` | 編集長 | ふくらます・反対する・比較するの視点（両側で共用） |
| `premises.md` | Claude `wl-premise-keeper` | 前提：確定／仮説／未決。版番号つき |
| `questions.md` | Claude `wl-premise-keeper` | 本人への質問（選択肢＋仮説＋仮説で進めた時の扱い） |
| `feedback/<YYYY-MM-DD>.md` | 本人（または本人の言葉を写す編集長） | 本人の返答・採否 |
| `board.md` | Codex `wl-phase-keeper` | 局面（発散／収束）、サイクル、候補の状態、次の論点 |
| `candidates/<W-NNN>.md` | Codex `wl-phase-keeper` | 候補の索引カード（要約・最新版の記録ID・経緯）。中身は各側の記録 |
| `adopted.md` | Codex `wl-intake-curator` | Muse の資料の取り込み／見送りと目的 |
| `intake/<IN-NNN>.md` | Codex `wl-intake-reader` | Muse の資料の抜粋（両側が同じ抜粋を読む） |
| `claude/` | Claude 側だけ | Claude の記録と `_seen.md`（処理済みの記録ID） |
| `codex/` | Codex 側だけ | Codex の記録と `_seen.md` |
| `digest/` | Codex `wl-digest` | `<D-ID>.html` と `_log.md`（集計・HTML・通知の結果） |

依頼にない置き場として足したもの: `lenses.md`（三役の視点を1か所で共用するため）、`intake/`（資料の抜粋を両側で共有し、Claude が `muse/reports/` を読まずに済むため）、`feedback/`（本人の返答の受け口。仮説の覆りを記録IDから引けるようにするため）。

## 1回の動き（詳細は PROTOCOL.md）
共通入力（`premises.md`・`board.md`・自側の `_seen.md`）を読む → 相手側の「処理済みでない完成済みの記録」を読む → 役割を必要なものだけ呼ぶ → 自側の置き場に記録を書く → `_seen.md` に追記。

## 記録ID
`<側>-<YYYYMMDD>-<HHMM>-<役>`。側は `C`（Claude）／`X`（Codex）。HHMM は**枠の予定時刻**（実際の開始時刻ではない）。同じ枠の再実行は同じIDのファイルを上書きする。時刻は日本時間（提案。本人が別を決めれば直す）。
完成した記録は最終行が `状態: 完成 <YYYY-MM-DD HH:MM>`。この行がないファイルは、誰も読まない・集計しない。

## 役割
- Claude 側: `.claude/agents/wl-*.md`
- Codex 側: `codex/roles/wl-*.md`
- 一覧と「誰が誰をレビューするか」は `PROTOCOL.md` の「役割」。
