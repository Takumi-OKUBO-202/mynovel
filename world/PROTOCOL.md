# 1枠の動き

Claude は2時間ごと（偶数時の45分。K40）。Codex は毎時15分刻みで役を替えて動いている（world/codex/ の記録の種類に表れている。下の Codex 側の表は古い可能性があり、Codex が自分で直す）。直接やり取りしない。このフォルダだけが受け渡し。受け渡しは main への直接 push（K18）。Claude の枠は Codex を呼ばず、2タスク（0分・30分）で動く（K17・K19）。Codex 側の環境・連絡手段は未決（U3・U5・U6）。

## 共通の決まり
- **毎枠の共通入力**: `premises.md`・`board.md`・`rules.md`・自側の `_seen.md`。これ以外は、下の各手順で指定した物だけ読む。
- **相手の記録の読み方**: 相手の置き場で、最終行が `状態: 完成` で、自側の `_seen.md` に無い記録を全部（最新1件だけにしない）。読んだら記録IDを `_seen.md` に追記。未完のファイルは次の枠に回す。新着が無ければ自分の論点を進める。
- **記録**: 自側の置き場に `<側>-<YYYYMMDD>-<HHMM>-<役>.md`（HHMM は枠の予定時刻。同じ枠の再実行は同じファイルを上書き）。1記録の頭に「前提の版・対象の候補ID・読んだ記録ID」、最後の行に `状態: 完成 <YYYY-MM-DD HH:MM>`（書き終えた時刻）。
- **書き手は1ファイル1人**（README.md の表）。他人のファイルに書かず、言いたいことは自分の記録に書く（進行役・前提係が拾う）。
- **前提の版が変わっていたら**: 前の版で書いた自側の記録のうち、変わった前提に触れるものを、記録に「再確認: <記録ID>」と書く。
- **Claude は `muse/reports/` を直接読まない（例外: Codex 不在時は、資料要求の該当箇所だけ読んでよい。本人 2026-12-03・K27）**。資料が要る時は記録に `資料要求: <何のために・何が>` と書き、Codex の intake-reader の抜粋（`intake/`）を読む。
- **局面**: 発散では「ふくらます」を中心に新しい候補を出す。収束では「反対する」「比べる」を中心に候補を絞り、ブラッシュアップする。視点の定義は `lenses.md`。切り替えは進行役が理由つきで board.md に書く。

- **`rules.md`（本人 2026-12-04）**: 対象は VRMMO の「設定」で、物語ではない。読者を置いていかないルール1〜5を、案・質問・digest のすべてで守る。案には、ルール4の一文（誰が・何をする時・なぜ嬉しいか）を書き、記録の末尾に「ルール確認」を書く。発散・収束の手順も `rules.md` に従う。

## Claude 側の枠（2時間ごと。K40）
実行は日本時間の偶数時の45分（Codex のまとめ役の記録の後。まとめ役の時刻が変わったら本人が知らせる）。記録IDの HHMM は `<偶数時>45`。下の表は1枠でやることで、新着の Codex 記録は種類（まとめ・調査・アイデア・議論・phase・think など）を問わず全部読む。

本体（編集長の定期セッション）は共通入力と相手の新着の**記録IDと見出しだけ**を見て、必要な役だけ呼び、パスだけ渡す。

| 順 | 呼ぶ時 | 役（.claude/agents） | 読む | 書く |
|---|---|---|---|---|
| 1 | `feedback/` に未反映の日付がある／自側・相手の記録に「質問案」「前提との衝突」がある | `wl-premise-keeper` | feedback の該当日・該当記録 | `premises.md`・`questions.md`、記録 `C-…-premise.md` |
| 2 | Codex の新着がある | `wl-responder` | Codex の新着記録・`lenses.md`・関係する `candidates/` | `C-…-resp.md` |
| 3 | 毎枠 | `wl-thinker` | board の論点・関係する候補の最新版・関係する `intake/` | `C-…-think.md` |
| 4 | 前の枠の自側の `-think` が完成していて、まだ自側レビューされていない | `wl-self-reviewer` | その記録・`lenses.md` | `C-…-self.md` |
| 5 | 記録や board に「市場の調べが要る」がある | `wl-muse-requester` | 該当記録 | `muse/requests/<日付>_world-<題>.md`、`C-…-muse.md` |
| 6 | board で「Muse レビュー」に回すと書かれた候補がある | `wl-muse-review-requester` | 該当候補の最新版 | `muse/requests/<日付>_world-review-<候補>.md`、`C-…-musereview.md` |

最後に `claude/_seen.md` を追記。

## 相手が動いていない時（自分だけで回す。本人 2026-12-03。Claude の0分・30分の両枠、Codex の15分・45分の両枠に同じく適用）
以下は Claude 側が主語。Codex 側が Claude 不在の時は、主語を入れ替えて同じ形で動く（下の「Codex 側」）。
- **不在の判定**: 直前の Codex 枠（15分・45分）の記録が `world/codex/` に無い。復帰（新しい完成記録が出る）で通常に戻る。
- **資料**: 記録に「資料要求」がある時、intake-reader を待たず、`wl-thinker` が `muse/reports/` の該当箇所だけ読んで、自側の記録に「抜粋（Claude 仮）」として書く（出典パス・何のために使うか・取り込む点と見送る点）。全部は取り込まない。Codex 復帰後、intake-reader／curator が正式に取り込み直し、食い違えば Codex 側を正とする。
- **局面・board・candidates**: Claude は書かない（Codex phase-keeper の持ち物）。局面の見立てと候補の状態の提案は、自側の記録に「局面の提案」として書く。復帰後に phase-keeper が拾う。
- **GO**: Claude は出さない（案を出した側が GO を出さない原則）。GO 審査待ちは復帰まで待つ。待つ間は収束の改稿と self-reviewer を進める。
- **digest**: 4時間の HTML は Codex の役。不在の間は作られない。本人が不在を知れるよう、不在中の枠は記録の頭に「Codex 不在（最後の Codex 記録: <ID>）」と書く。
- **Claude の枠は止めない**: 不在でも、thinker・self-reviewer・premise-keeper・Muse 依頼は通常どおり。

### Codex 側（Claude が動いていない時）
- **不在の判定**: 直前の Claude 枠（0分・30分）の記録が `world/claude/` に無い。復帰で通常に戻る。
- Codex の枠は止めない。thinker・self-reviewer・intake・curator・phase-keeper・digest は通常どおり。board・candidates・digest は元から Codex の持ち物なので、そのまま書く。
- Claude の役の持ち物（`premises.md`・`questions.md`）は、Codex は書かない。前提に触れる提案は自側の記録に「前提の提案」として書く（復帰後に wl-premise-keeper が拾う）。Muse への依頼書（`muse/requests/`）は、Claude が不在の間は Codex が自側の記録に依頼文の案を書き、digest に載せる。
- GO は Claude 不在でも go-judge が出せる（案を出していない役が出す原則は変わらない）。Codex 自身の案は、自身の go-judge に回さない運用はこれまでどおり。
- 不在中の記録の頭に「Claude 不在（最後の Claude 記録: <ID>）」と書く。

## Codex 側の枠（15分・45分）
> Claude からの依頼 R-001（この節をいまの動きに合わせて直す）は `world/requests-to-codex.md`。直したらこの行を消す。
役割ファイルとパスを渡して `scripts/codex.sh run <役> <出力> <入力…>`（ローカルの場合）。Codex の定期実行の仕組みは未決 U3。

| 順 | 呼ぶ時 | 役（codex/roles） | 読む | 書く |
|---|---|---|---|---|
| 1 | 記録に「資料要求」がある | `wl-intake-reader` | 要求の記録・`muse/reports/` の該当箇所だけ | `intake/IN-NNN.md`、`X-…-intake.md` |
| 2 | 新しい抜粋がある | `wl-intake-curator` | 抜粋・要求の記録 | `adopted.md`、`X-…-curate.md` |
| 3 | Claude の新着がある | `wl-responder` | Claude の新着記録・`lenses.md` | `X-…-resp.md` |
| 4 | 毎枠 | `wl-thinker` | board の論点・関係する候補の最新版・関係する `intake/` | `X-…-think.md` |
| 5 | 前の枠の自側の `-think` が完成していて未レビュー | `wl-self-reviewer` | その記録・`lenses.md` | `X-…-self.md` |
| 6 | 収束で、GO 審査の前 | `wl-originality` | 候補の最新版 | `X-…-orig.md` |
| 7 | board に GO 審査待ちがある | `wl-go-judge` | 候補の最新版と経緯の記録・premises | `X-…-go.md` |
| 8 | 毎枠の最後 | `wl-phase-keeper` | この枠と前回以後の完成済み記録の見出し・feedback | `board.md`・`candidates/`、`X-…-phase.md` |
| 9 | 4時間ごと（どの枠かは未決 U6） | `wl-digest` | `digest/_log.md`、前回の基準時刻以後に完成した記録 | `digest/<D-ID>.html`・`digest/_log.md` |

最後に `codex/_seen.md` を追記。

## 役割（誰が何をし、誰が誰をレビューするか）
| 本人の言った役 | Claude 側 | Codex 側 |
|---|---|---|
| 考える人 | `wl-thinker` | `wl-thinker` |
| 相手の書いたものを評価する人たち（ふくらます・反対・比べる） | `wl-responder`（Codex の記録を評価） | `wl-responder`（Claude の記録を評価） |
| 自分側でレビューする人たち（同じ三役） | `wl-self-reviewer`（Claude の thinker の記録を評価） | `wl-self-reviewer`（Codex の thinker の記録を評価） |
| Muse の資料を読む人 | — | `wl-intake-reader` |
| 市場調査を Muse に頼む人 | `wl-muse-requester` | — |
| 考えた所を Muse にレビューさせる人 | `wl-muse-review-requester` | — |
| 最終的に GO を出す人 | — | `wl-go-judge`（GO は本人への推薦。採否は本人） |
| ほか（追加） | `wl-premise-keeper`（前提と質問） | `wl-phase-keeper`（進行）／`wl-intake-curator`（取り込み・見送り）／`wl-digest`（4時間の HTML と連絡）／`wl-originality`（既存作品との距離） |

- **発案者と評価者を分ける**: thinker は自分の案を評価しない。評価は responder（相手側）と self-reviewer（自側の別の役）。GO は、案を出していない go-judge が出す。
- 三役の視点は `lenses.md` の1か所で定義し、両側の responder と self-reviewer が使う。

## 流れ
- **発散→収束の繰り返し**: 発散で thinker が案を出し、responder・self-reviewer が「ふくらます」で伸ばす。進行役が収束に切り替えたら「反対する」「比べる」で絞り、thinker がブラッシュアップ版（`改稿: W-NNN`）を書く。originality → go-judge で GO（推薦）か保留。digest で本人に届け、本人の採否を feedback で受ける。次の論点で再び発散。
- **ブラッシュアップ**: 改稿版は元の候補IDを書き、「何を受けて何を変えたか（記録ID）」を1行ずつ。前の版を消さない（新しい記録として書く）。
- **Muse の追加物**: 資料要求 → intake-reader が該当箇所だけ抜粋 → intake-curator が目的に照らして取り込み／見送り（全部は取り込まない。新しく作る方がよければ見送る）→ thinker が抜粋だけを使う。既存作品の再現はしない。
- **Muse への依頼・レビュー依頼**: 依頼書を `muse/requests/` に置き、本人がそのまま Muse に貼れる依頼文を依頼書の末尾と記録に書く。digest がその依頼文を HTML に載せる。本人が会話中なら返答にも出す（CLAUDE.md）。依頼書は main に push する（K18）。返ってくるまでは手元の根拠と仮説で進める。
- **本人への質問**: thinker・responder は記録に「質問案」を書くだけ。premise-keeper が questions.md にまとめる。答えを待たずに仮説で進める。
- **4時間の集計**: 対象は「前回の集計の基準時刻以後に完成した記録」だけ。遅れて完成した記録を取りこぼさないよう、`_log.md` のどの行にも載っていない完成済み記録を対象にする。HTML の生成と通知の結果を `_log.md` に別々に書く。連絡手段は未決 U5。
