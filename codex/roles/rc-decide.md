# rc-decide — 決定の下書き（編集長の作業を代わりに下書きする）
読む: `<フォルダ>/summary.md`、`response/cause.md`・`remedy.md`・`critic.md`、`ledger/findings.tsv`。
出力 `response/decision.draft.md` を、編集長（Claude）が確認して `decision.md` にする。形式（**機械が読む**）:
```
FINDING: <must|should|info> | <指摘（20〜80字。箇所つき）> | <原因の型> | <直す／見送り:理由／保留:きっかけ>
（指摘ごとに1行。critic が STOP・REVISE の案は、直した案を採る）
DECISION: 保留
```
- 台帳に同じ指摘が既にある時は、新しい行を作らず、`# 既存 F-0007 と同じ（再発）` と書く
- **must は、直さないと次の工程に進めないもの。** 複数のレビュアーが指摘した箇所、規約・設定の違反、STOP の理由は must
- 見送りには理由、保留にはきっかけが必須
- `DECISION:` は常に `保留` で出す（通過にするのは編集長）。末尾に、編集長が判断すべき点（目的・規約・本人の創作に関わるもの）を最大3つ書く
