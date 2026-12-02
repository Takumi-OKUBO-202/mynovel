# Muse との受け渡し

Muse（Meta の AI エージェント）は市場調査と文体調査の担当。GitHub の **main** を Deploy Key で読み書きする。

## 置き場所

| 場所 | 書く人 | 中身 |
|---|---|---|
| `muse/requests/<YYYY-MM-DD>_<テーマ>.md` | Claude（編集長）。Codex の market-auditor が案を書くこともある | 調査の依頼書 |
| `muse/reports/style/` | **Muse** | 文体の調査（人気作品を読んだ記録）。依頼①、実施中 |
| `muse/reports/market/` | **Muse** | 市場の調査。依頼②、文体の後 |
| `muse/reports/<...>.audit.md` は置かない | — | 監査結果は `concept/market.md` に入れる |

## 依頼書の形式

```markdown
# 依頼: <テーマ>
- 期限: YYYY-MM-DD
- 知りたいこと: （質問を番号つきで。最大7問）
- 調べる範囲: （サイト・期間・ランキングの種類）
- 結果の形式: 表＋出典URL＋取得日。数字には母数と取得方法を書く
- 置き場所: muse/reports/<YYYY-MM-DD>_<テーマ>.md
```

## 結果に必ず入れてほしいこと（監査で見る点）

1. 出典（URL）と取得日
2. 数字の母数・期間・取得方法（例: 「なろう日間ランキング上位100作、2026-12-01時点」）
3. 事実と Muse の解釈を分けて書く
4. 分からなかったことは「不明」と書く

## 流れ

1. Claude が `muse/requests/` に依頼書を置き、main に push する。
2. Claude は、本人が Muse に貼れる依頼文をチャットに出す。本人がそれを Muse に貼る。
3. Muse が調査して `muse/reports/style/` または `muse/reports/market/` に置き、main に push する（Claude 側はこのフォルダを編集しない）。
4. Codex の market-auditor が監査する。文体は `concept/style-findings.md` に入れ、編集長が本人と確認して `rules/style.md` にする。市場は `concept/market.md` に入れる。
