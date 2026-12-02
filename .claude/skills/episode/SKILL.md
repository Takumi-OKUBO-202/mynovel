---
name: episode
description: 連載の1話を、プロット→Codexのプロットレビュー→初稿→Codexのレビュアー→編集長の判断→機械修正と改稿→確定→記録まで進める。第1〜3話は冒頭の関門（G3）を通してからまとめて確定する。「第◯話を書く」「次の話」「続きを書いて」で使う。引数は話数（例: 004）。
---

# 1話を書く

手順は `docs/workflow.md`「2. 連載」。話数は3桁（`NNN`）。Codex の作業は `scripts/codex.sh` を `run_in_background` で回し、完了通知を待つ。`review` が「中断」で終わった、または STOP が出た時は、次の工程に進まず判断を保留する。

## 第1〜3話（G3 を通してから確定する）
1. 第1話のプロットの前に、`media/author-notes.md` に **本人の最初の選択と、第1話の山場の台詞（または譲れない一言）**が記録されているか確認する。無ければ本人に決めてもらって記録し、プロットに入れる。
2. 第1・2・3話を、plotter → `review plot` → writer の順に、**直前話は初稿（`manuscript/draft/`）でつないで**書く（第2話は第1話の初稿の最後の場面を読む）。プロットの冒頭に、直前話の終幕から引き継ぐ状況と人物の状態を書く。
3. 3話の初稿が揃ったら `scripts/codex.sh review opening 001 003`（G3）。**冒頭3行の継続判断と、第3話末の「次を読むか」は別に集計されたものを見る。**
4. 話ごとに `review/<NNN>/decision.md` を書く（G3 と話別の指摘を話ごとに割り振る）。改稿で冒頭3行か第3話末が変わったら `review opening` を回し直す。以降は「確定まで」の6〜9へ。確定は3話まとめて行う。

## 第4話以降
1. `HANDOFF.md` で現在地を確認。直前の話が `manuscript/final/` に無ければ先に確定させる。
2. `plot/episodes/<NNN>.md` が無ければ plotter に作らせる。**章の山場の話は、先に本人に選択と台詞を決めてもらい `media/author-notes.md` に記録する。**
3. `scripts/codex.sh review plot <NNN>` → summary だけを読み、「必ず直す」・STOP があれば plotter に1回直させる。
4. writer に初稿を書かせる（パスを渡す。本文を貼らない）。
5. `scripts/codex.sh review episode <NNN>`（**その話のプロットの「目的と観点」に合わせて役を選ぶ** `--roles "…"`。指定しなければ暫定の既定5人。`docs/cadence.md`）。指摘の期限（この話／章の中）は編集長が決め、迷う時は本人に聞く。

## 確定まで
6. **`summary.md` と `rule-proposals.md` だけを読み**、`review/<NNN>/decision.md` を書く。`scripts/codex.sh respond review/<フォルダ>` で `response/decision.draft.md`（`FINDING:` 行）を作らせ、確認して `decision.md` にし（末尾に `DECISION: 通過` か `保留`、条件付きなら `CONDITIONS_MET: yes`）、`python3 scripts/ledger.py import review/<フォルダ>/decision.md` で台帳に登録する。**同じ原因の型が2回目なら個別に直さず、`rules/checks.tsv` に検査を足して規約化する**（`ledger.py recur`）。STOP は `docs/gates.md` に従う。採用したルール案は `rules/style.md` に入れる。重要な修正は `media/metrics/changes.md` に記録する。
7. 機械修正があれば `scripts/codex.sh run fixer review/<NNN>/fixer.md review/<NNN>/decision.md manuscript/draft/<NNN>.md`。続けて writer に改稿させる（1回）。
8. 確定前に機械で確認する: `grep -n "【要確認" manuscript/draft/<NNN>.md`（残っていれば確定しない）、`rules/style.md` の機械で拾える禁止表記、`rv-style` の「確定を保留すべきもの」と検査失敗（残っていれば確定しない）。**`media/author-notes.md` の本人の選択・台詞が本文に残っているかを照合し、外れていたら本人に確認する。**編集長が改稿を頭から通読し、問題がなければ `manuscript/final/<NNN>.md` に移す。
8b. 直した指摘は `ledger.py fixed <ID> <場所>` にし、**`scripts/codex.sh verify review/<フォルダ> <修正したファイル>` で別の役に検証させる**（直した本人は完了にできない）。関門（第1〜3話・章の終わり）は `scripts/gate.sh review/<フォルダ>` が OK を返すまで、次の工程に進まない。
9. `scripts/codex.sh run archivist review/<NNN>/archivist.md HANDOFF.md manuscript/final/<NNN>.md plot/episodes/<NNN>.md review/<NNN>/decision.md`。commit して push。
10. 話数が3の倍数（第1〜3話を除く）か、**章の終わりの話**なら、次の話に入る前に `scripts/codex.sh review arc <NNN-2> <NNN>`（G5）。summary を読み、STOP は保留、条件付きは次の3話のプロットへの反映先を `decision.md` に書いてから再開する。

## G4（初回の公開前）
`scripts/codex.sh run mk-platform review/g4/mk-platform.md concept/platform.md media/production-log.md media/package.md media/author-notes.md` を回し、`docs/gates.md` の G4 を1項目ずつ確認して `review/g4/decision.md` に書く（「合わない」「未確認」が残るなら止める）。本人の承認をもらう。公開・投稿は本人が行う。

本人への報告は、確定した話数・字数・読者役4人の「次を読むか」・本人に決めてほしい点だけ。
