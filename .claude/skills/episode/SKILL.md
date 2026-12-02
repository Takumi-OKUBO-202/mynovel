---
name: episode
description: 連載の1話を、プロット→Codexのプロットレビュー→初稿→Codexのレビュアー9人→編集長の判断→機械修正と改稿→確定→記録まで進める。「第◯話を書く」「次の話」「続きを書いて」で使う。引数は話数（例: 004）。
---

# 1話を書く

手順は `docs/workflow.md`「2. 連載」。話数は3桁（`NNN`）。Codex の作業は `scripts/codex.sh` を Bash の `run_in_background` で回し、完了通知を待つ。

1. `HANDOFF.md` で現在地を確認。直前の話が `manuscript/final/` に無ければ、そちらを先に確定させる。
2. `plot/episodes/<NNN>.md` が無ければ plotter に作らせる。
3. `scripts/codex.sh review plot <NNN>` → `review/<NNN>/plot/summary.md` だけを読み、「必ず直す」があれば plotter に1回直させる。
4. writer に初稿を書かせる（パスを渡す。本文を貼らない）。
5. `scripts/codex.sh review episode <NNN>`（レビュアー9人が並行、rv-chief が統合）。
6. **`review/<NNN>/summary.md` と `rule-proposals.md` だけを読み**、`review/<NNN>/decision.md` を書く（直す項目と指摘元のレビュアー名、機械修正、採用するルール案）。採用したルール案は `rules/style.md` に入れる。
7. 機械修正があれば `scripts/codex.sh run fixer review/<NNN>/fixer.md review/<NNN>/decision.md manuscript/draft/<NNN>.md`。続けて writer に改稿させる（1回）。
8. 編集長が改稿を頭から通読し、問題がなければ `manuscript/final/<NNN>.md` に移す。
9. `scripts/codex.sh run archivist HANDOFF.md manuscript/final/<NNN>.md plot/episodes/<NNN>.md review/<NNN>/decision.md`。commit して push。
10. 話数が3の倍数なら、次の話に入る前に `scripts/codex.sh review arc <NNN-2> <NNN>` を回し、summary を読んで次の3話のプロットに反映する。

本人への報告は、確定した話数・字数・読者役4人の「次を読むか」・本人に決めてほしい点だけ。
