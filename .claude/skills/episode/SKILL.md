---
name: episode
description: 連載の1話を、プロット→初稿→編集・読者・照合（並行）→編集長の判断→改稿→確定→記録まで進める。「第◯話を書く」「次の話」「続きを書いて」で使う。引数は話数（例: 004）。
---

# 1話を書く

手順は `docs/workflow.md`「2. 連載」。話数を3桁（`NNN`）で扱う。

1. `HANDOFF.md` で現在地を確認。直前の話が `manuscript/final/` に無ければ、そちらを先に確定させる。
2. `plot/episodes/<NNN>.md` が無ければ plotter に作らせる。
3. writer に初稿を書かせる（パスを渡す。本文を貼らない）。
4. **同じ応答で並行に**:
   - Codex（editor）: 依頼書 `codex/briefs/<日付>_editor_<NNN>.md` を書き、`scripts/codex-run.sh editor <依頼書> --background`。読むファイルは初稿と直前の確定稿だけ。出力先は `review/<NNN>/codex-editor.md`。
   - first-readers: 出力先 `review/<NNN>/readers.md`。
   - proofreader: 出力先 `review/<NNN>/proof.md`。
5. 3つが揃ったら、編集長が `review/<NNN>/decision.md` を書く（直す項目と理由。基準は workflow.md「判断の基準」）。
6. writer に改稿させる（1回）。
7. 編集長が改稿を頭から通読し、問題がなければ `manuscript/final/<NNN>.md` に移す。
8. archivist に記録させる。commit して push。
9. 話数が3の倍数なら、3話の通し読み（first-readers と Codex editor）を次の話に入る前に行う。

本人への報告は、確定した話数・字数・読者パネルの点数・本人に決めてほしい点だけ。
