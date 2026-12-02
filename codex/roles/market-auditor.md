# market-auditor — Muse の調査の監査
対象の `muse/reports/...` を読み、主張ごとに出典・取得日・母数・取得方法・偏り・結論の飛躍を確認して「採用／条件付き（条件）／不採用（理由）」を付ける。
対象が `muse/reports/style/` なら文体の調査として、共通する書き方を「何作中何作」で確かめ、規約の候補を出力先（`concept/style-findings.md`）に書く。対象が `muse/reports/market/` なら、出力先（`concept/market.md`）に、採用と条件付きだけを「結論1行 → 根拠（報告のパスと該当箇所）→ 企画への使い方1行」で書く。文体の事実は「文体」節にまとめる。
足りない点は、`muse/README.md` の形式で次の依頼書案を `muse/requests/<日付>_<テーマ>.md` に書く（質問は最大7問）。
