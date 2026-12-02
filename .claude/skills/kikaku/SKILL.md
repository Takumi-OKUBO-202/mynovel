---
name: kikaku
description: 新しい作品の企画を立ち上げる。掲載規約の確認（G0）→Muse の調査の監査→アイデア出し→企画書→反対役と審査員のレビュー（G1）→本人の承認→設定→パッケージ（G2）→キャラデザ→第1章のプロットまで進める。「企画を立てる」「新作を始める」で使う。
---

# 企画の立ち上げ

`docs/workflow.md`「1. 企画」の表を順に進める。各段の前に出力ファイルがあるかを確認し、あれば飛ばす。**ただし関門（G0〜G2）は、`review/.../decision.md` に通過の記録が無ければ「あった」とみなさない。** Codex の作業は `scripts/codex.sh` を `run_in_background` で回し、完了通知を待つ。`review` が「中断」で終わったら判断を保留し、再実行する。

1. **G0 掲載規約（アイデア出しの前）**: Muse の報告（掲載規約・出版側の AI 方針）が `muse/reports/market/` に届いていなければ、本人に届き次第と伝えて待つ。届いたら `scripts/codex.sh run mk-platform concept/platform.md muse/reports/market/<該当ファイル>`。**判定が「合わない」「未確認」の工程があれば本人に報告し、作り方を決めてもらう。**本人の確認を `decision.md` に残す。
2. 市場・文体の報告が届いたら `scripts/codex.sh run market-auditor concept/market.md muse/reports/market/<ファイル>`、文体は `... concept/style-findings.md muse/reports/style/`。文体の規約案を編集長が書き、本人に確認して `rules/style.md` にする（最大5点）。
3. idea-man（sonnet）→ Codex `ideas`（`scripts/codex.sh run ideas concept/ideas-codex.md concept/ideas.md concept/market.md`、idea-man の後）。
4. 両方の推し案を表にして本人に選んでもらう（AskUserQuestion、最大4択）。**本人に「この作品の核」（主人公が何を選ぶ話か）を一言で書いてもらい、`media/author-notes.md` に記録する。**
5. series-architect → `scripts/codex.sh review pitch`（G1）→ summary を読む。STOP・条件付きなら series-architect に直させ、**直しと照合した結果**を `decision.md` に書いて再度 `review pitch`（同じ指摘で STOP が2回続いたら設計に戻す）。
6. **企画書を本人に見せて承認をもらう。承認前に bible とプロットに進まない。**
7. setting-keeper → marketer（`media/package.md`）→ `scripts/codex.sh review package`（G2。採用案と点を `review/package/decision.md` に）→ `art-director`・`artist`・`art-checker`（この順に `run`。`art-checker` が作り直しと判定したら、仕様か画像を直して再検品し、合格画像を基準にする）→ **本人に第1話の最初の選択と山場の台詞（または譲れない一言）を決めてもらい `media/author-notes.md` に記録** → plotter（第1〜3話）。
8. `HANDOFF.md` を更新し、commit して push する。
