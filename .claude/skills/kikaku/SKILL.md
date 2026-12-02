---
name: kikaku
description: 新しい作品の企画を立ち上げる。Muse の市場調査の監査からアイデア出し、企画書、書籍化・コミカライズ評価、本人の承認、設定、キャラデザ、第1章のプロットまで進める。「企画を立てる」「新作を始める」「次の作品を考える」で使う。
---

# 企画の立ち上げ

`docs/workflow.md`「1. 企画」の表を順に進める。各段の前に、前の段の出力ファイルがあるかを確認し、あれば飛ばす（途中から再開できる）。

1. `muse/reports/` に未監査の報告があれば market-analyst に渡す。無ければ、`muse/requests/` の依頼が Muse に届いているか本人に確認し、**Muse に貼れる依頼文をチャットに書く**。
2. 文体の調査が監査済みなら、編集長が `rules/style.md` の案を書き、本人に確認する（最大5点を質問）。
3. idea-man（sonnet）に案を出させ、同じ回で Codex（ideas）の依頼書を `codex/briefs/` に書いて `scripts/codex-run.sh ideas <依頼書>` で回す。
4. 両方の推し案を表にして本人に選んでもらう（AskUserQuestion、最大4択）。
5. series-architect → media-mix-producer。評価で直す点が出たら series-architect に1回だけ戻す。
6. **企画書を本人に見せて承認をもらう。承認前に bible とプロットに進まない。**
7. setting-keeper → visual-director（仕様書）→ Codex（artist）→ visual-director（検品）→ plotter。
8. `HANDOFF.md` を更新し、commit して push する。

呼び出しはエージェントごとに1回を基本にし、返答は結論とパスだけにさせる。
