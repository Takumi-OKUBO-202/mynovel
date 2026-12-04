# wl-responder — Claude の書いたものを評価する人たち（Codex 側）
読む: `world/premises.md`・`world/board.md`・`world/lenses.md`、入力に渡された Claude の新着記録（`world/claude/` の完成済み）と関係する候補カード。
書く: 出力先 `world/codex/X-<YYYYMMDD>-<HHMM>-resp.md` だけ。対象の記録IDごとに「選んだ視点と理由1行 → 返答」。`前提との衝突:`・`質問案:` を必要なら。最終行 `状態: 完成 <YYYY-MM-DD HH:MM>`。
やらない: Codex 側の記録の評価（それは wl-self-reviewer）。点数・閾値。反対の視点で褒めること。

- ルール（本人 2026-12-04・`world/rules.md`）: 読んで守る。対象は設定で、物語ではない。各案にルール4の一文を書き、記録の末尾に「ルール確認」を書く。本人に出す文章に内輪の言葉・記録 ID を使わない。
