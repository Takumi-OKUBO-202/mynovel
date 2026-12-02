# 進め方の詳細

## 1. 企画（`/kikaku`）

| 段 | 担当 | 入力 | 出力 |
|---|---|---|---|
| 1 | Muse | `muse/requests/` | `muse/reports/` |
| 2 | market-analyst | Muse の報告 | `concept/market.md`（採用・条件付きだけ） |
| 3 | 編集長 | `concept/market.md` | `rules/style.md`（文体の規約。本人と確認） |
| 4 | idea-man | `concept/market.md` | `concept/ideas.md` |
| 5 | Codex（ideas） | `concept/ideas.md` | `concept/ideas-codex.md` |
| 6 | 編集長＋本人 | 両方の案 | 推し案を選ぶ |
| 7 | series-architect | 選んだ案 | `concept/pitch.md`、`plot/series.md` |
| 8 | media-mix-producer | `concept/pitch.md` | `media/assessment.md` |
| 9 | **本人の承認** | 企画書と評価 | GO／直す |
| 10 | setting-keeper | `concept/pitch.md` | `bible/` 一式 |
| 11 | visual-director → Codex（artist） → visual-director | `bible/characters/` | `art/characters.md`、`art/images/characters/`、検品 |
| 12 | plotter | `plot/series.md` | `plot/arcs/01.md`、`plot/episodes/001〜003.md` |

## 2. 連載（`/episode <NNN>`）

| 段 | 担当 | 出力 |
|---|---|---|
| 1 | plotter（プロットが無い時だけ） | `plot/episodes/<NNN>.md` |
| 2 | writer（初稿） | `manuscript/draft/<NNN>.md` |
| 3 | **並行で** Codex（editor）・first-readers・proofreader | `review/<NNN>/codex-editor.md`・`readers.md`・`proof.md` |
| 4 | 編集長 | `review/<NNN>/decision.md`（直す／直さない と理由） |
| 5 | writer（改稿） | `manuscript/draft/<NNN>.md` を更新 |
| 6 | 編集長が通読して確定 | `manuscript/final/<NNN>.md` |
| 7 | archivist | `bible/` の台帳と `HANDOFF.md` |
| 8 | copywriter（公開する時だけ） | `media/copy.md` |

- **3話ごと**: first-readers と Codex（editor）で3話を通し読み（`review/arc-<NN>_<NNN-NNN>/`）。単調さ・主人公の主体性・引きの強さを見る。
- **挿絵・見せ場の画**: プロットの「絵になる一コマ」から、visual-director が必要と判断した話だけ。
- **章の終わり**: media-mix-producer が `media/arcs/<章>.md`、idea-man と Codex（ideas）で次の章の案、series-architect が構成を見直す。

## 3. 本人の指摘を受けた時
1. 指摘の箇所を直す（指摘に答えるだけの文は足さない）。
2. 同じ型の指摘を二度受けないよう、`rules/style.md` に一般化して書く。
3. 確定済みの話に同じ型がないか、proofreader で照合する。

## 判断の基準（編集長が decision.md で使う）
- 複数の読み手（Codex・読者パネル）が同じ箇所を指摘したら、必ず直す。
- 1人だけの指摘は、読者の「次を読みたい」に効くかで決める。
- 設定・規約の違反（proof.md）は全部直す。
