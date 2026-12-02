# レビューを受けたときの標準プロセス

レビューや本人の指摘は、答えではなく**症状の観測**。症状を消すのではなく、**原因を直し、直ったことを別の人が確かめ、二度と忘れない仕組みに入れる**。

## 忘れない・守らせるための3つの仕組み（人や AI の記憶に頼らない）
1. **台帳（`ledger/findings.tsv`）が唯一の記録。** 本人の指摘・レビューの指摘・組織の指摘のすべてを入れる。状態は `open → fixed → verified`（見送りは理由つき `wontfix`、保留はきっかけつき `deferred`）。`scripts/ledger.py` が管理する。
2. **直した本人は完了にできない。** `fixed` を `verified` にできるのは、**別の役（`rc-verify`）の検証結果を `ledger.py apply-verify` で反映した時だけ。** 関門（`scripts/gate.sh`）は、台帳に未解決（open・未検証の fixed）の must がある対象を通さない。
3. **ルールには検査を付ける。** 規約は `rules/checks.tsv`（機械で拾える）に1行足すか、「人の判断」と明記して `rv-regress`（過去の指摘・規約の再発を毎回照合する役）の対象にする。`review episode`・`review opening` の前に `scripts/rules-check.sh` が自動で走る。**検査の無い規約は作らない。**

セッションの開始時、`.claude/settings.json` の SessionStart フックが `ledger.py brief`（未解決の件数・本人の指摘）を自動で表示する。**本人から指摘を受けたら、その場で `ledger.py add --source 本人` で台帳に入れる**（直す前に）。

## 手順
```
受付(rv-chief) → 原因(rc-cause) → 対策案(rc-remedy) → 対策への反対(rc-critic) → 決定の下書き(rc-decide) → 編集長が決定
   → 台帳に登録(ledger.py import) → 修正 → 検証(rc-verify・別の役) → 台帳を verified に → 関門(gate.sh)
```
| 段 | 担当 | 出力 |
|---|---|---|
| 受付 | `rv-chief`（統合）。`rv-regress` が過去の指摘の再発を拾う | `summary.md` |
| 原因 | `rc-cause`（Codex）。台帳の全件を見て、再発・過去の同型を探す。目的への効きは1行だけ | `response/cause.md` |
| 対策案 | `rc-remedy`（Codex）。A 修正／B 再発防止（検査を付ける）／C 設計変更 | `response/remedy.md` |
| 対策への反対 | `rc-critic`（Codex）。守られるか・再発の繰り返しでないか・新しい隙間 | `response/critic.md`（`CRITIC:` 行） |
| 決定の下書き | `rc-decide`（Codex） | `response/decision.draft.md`（`FINDING:` 行） |
| 決定 | **決める前に相談者（`counsel`、Codex）に聞く**（`docs/consult.md`）。編集長（Claude）が確認し、**目的・規約・本人の創作に関わる点は本人が決める** | `decision.md`（`DECISION: 通過` など） |
| 登録 | スクリプト `ledger.py import` | 台帳 |
| 修正 | 作品: `writer`（Claude）／機械修正: `fixer`（Codex）／組織: 編集長 | 修正と `ledger.py fixed <ID> <場所>` |
| 検証 | `rc-verify`（Codex。直した人とは別）。**指摘ごとの完了条件だけで合否を判定**し、条件外の弱点は新しい指摘として台帳に入れる（不合格にしない） | `response/verify.md` → `ledger.py apply-verify` |
| 関門 | スクリプト `gate.sh` | OK／NG |

呼び出し: `scripts/codex.sh respond <フォルダ>`（原因〜決定の下書き）、`scripts/codex.sh verify <フォルダ> <修正したファイル…>`。

## 担当の分け方（すべてを Claude Code がやらない）
| 担当 | やること | 理由 |
|---|---|---|
| **スクリプト（機械）** | 台帳の登録・状態管理・未解決の見張り、規約の機械検査、関門の判定、セッション開始時の表示 | 決まりきった作業。トークンを使わず、忘れも手抜きもない |
| **Codex** | レビュー、原因分析、対策案、対策への反対、決定の下書き、**修正の検証**、過去の指摘の再発照合、機械修正、台帳の要約、画像、市場・規約の監査 | 読む・照合する・調べる作業。Claude と別のモデルなので、書いた側と見る側が分かれる |
| **Claude Code** | 創作（企画・設定・プロット・本文）、`decision.md` の最終確認、本人との対話、本人に聞く点の整理 | 作品の質を決める部分と、人に責任を持つ判断だけ |
| **本人** | 目的・規約・作品の核・公開と投稿・Muse への依頼 | 本人にしか決められない |

## 完了条件（検証を収束させる）
指摘を台帳に入れる時に、**「何ができたら直ったと言えるか」を先に決める**（`FINDING:` の6番目、`ledger.py accept`）。直した後は変えられない。検証役は完了条件だけで判定する。

## 守ること
0. **毎話あれもこれもやらない**: 指摘には「この話」か「章の中」の期限を付けられる。どちらかは編集長（迷う時は本人）が決める（`docs/cadence.md`）。
1. 原因の型が**同じものが2回出たら**、個別の修正をやめて型ごと直す（`ledger.py recur` が「規約化が必要」を出す）。
2. 文書やルールを足す時は、増やしすぎないよう、統合・削除できるものがないか見る。
3. 測り方（`docs/rubric.md`）をラウンドの途中で変えない。
4. 「目的との乖離」は**最後に1行確かめる程度**。指摘を消すためだけの修正、点数のためだけの修正をしない、だけ守る（`docs/purpose.md`）。
