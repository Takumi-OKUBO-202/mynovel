---
name: kikaku
description: 新しい作品の企画を立ち上げる。Muse の調査の監査（Codex）からアイデア出し（Claude と Codex）、企画書、Codex のレビュー、本人の承認、設定、キャラデザ（Codex）、第1章のプロットまで進める。「企画を立てる」「新作を始める」で使う。
---

# 企画の立ち上げ

`docs/workflow.md`「1. 企画」の表を順に進める。各段の前に、出力ファイルがあるかを確認し、あれば飛ばす（途中から再開できる）。Codex の作業は `scripts/codex.sh` を `run_in_background` で回す。

1. `muse/reports/` に未監査の報告があれば `scripts/codex.sh run market-auditor concept/market.md muse/reports/<ファイル>`。無ければ、本人が Muse に貼れる依頼文をチャットに書く。
2. 文体の監査が済んだら、編集長が `rules/style.md` の案を書き、本人に確認する（最大5点）。
3. idea-man（sonnet）と Codex `ideas`（`scripts/codex.sh run ideas concept/ideas-codex.md concept/ideas.md concept/market.md`）。Codex は idea-man の後に回す。
4. 両方の推し案を表にして本人に選んでもらう（AskUserQuestion、最大4択）。
5. series-architect → `scripts/codex.sh review pitch` → summary を読み、series-architect に1回だけ直させる。
6. **企画書を本人に見せて承認をもらう。承認前に bible とプロットに進まない。**
7. setting-keeper → Codex `art-director`・`artist`・`art-checker`（この順に `run`）→ plotter。
8. `HANDOFF.md` を更新し、commit して push する。
