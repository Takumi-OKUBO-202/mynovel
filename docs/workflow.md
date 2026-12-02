# 進め方の詳細

`codex.sh` は `scripts/codex.sh`。Codex の役割は `codex/roles/`。

## 1. 企画（`/kikaku`）

| 段 | 担当 | 出力 |
|---|---|---|
| 1 | Muse | `muse/reports/` |
| 2 | Codex `market-auditor` | `concept/market.md`（採用・条件付きだけ）、足りない点の依頼書案 |
| 3 | 編集長＋本人 | `rules/style.md`（文体の規約） |
| 4 | idea-man（sonnet） | `concept/ideas.md` |
| 5 | Codex `ideas` | `concept/ideas-codex.md` |
| 6 | 編集長＋本人 | 推し案を選ぶ |
| 7 | series-architect（sonnet） | `concept/pitch.md`、`plot/series.md` |
| 8 | Codex `review pitch`（5人＋media-mix） | `review/pitch/summary.md` |
| 9 | series-architect（1回だけ直す） → **本人の承認** | GO／直す |
| 10 | setting-keeper（sonnet） | `bible/` 一式 |
| 11 | Codex `art-director` → `artist` → `art-checker` | `art/characters.md`、`art/images/characters/` |
| 12 | plotter（sonnet） | `plot/arcs/01.md`、`plot/episodes/001〜003.md` |

## 2. 連載（`/episode <NNN>`）

| 段 | 担当 | 出力 |
|---|---|---|
| 1 | plotter（sonnet、プロットが無い時だけ） | `plot/episodes/<NNN>.md` |
| 2 | Codex `review plot <NNN>`（4人） | `review/<NNN>/plot/summary.md` |
| 3 | 編集長（summary だけ読み、必要なら plotter に1回直させる） | — |
| 4 | writer（sonnet、初稿） | `manuscript/draft/<NNN>.md` |
| 5 | Codex `review episode <NNN>`（9人＋統合） | `review/<NNN>/summary.md`、`rule-proposals.md` |
| 6 | 編集長（summary だけ読む） | `review/<NNN>/decision.md`（直す項目・指摘元・機械修正・採用するルール案） |
| 7 | Codex `fixer`（機械修正） → writer（sonnet、改稿1回） | `manuscript/draft/<NNN>.md` |
| 8 | 編集長が通読して確定 | `manuscript/final/<NNN>.md` |
| 9 | Codex `archivist` | `bible/` の台帳、`review/reviewer-stats.md`、`HANDOFF.md` |
| 10 | Codex `copywriter`（公開する時だけ） | `media/copy.md` |

- **3話ごと**: Codex `review arc`（確定稿の通し読み、5人）。単調さ・主人公の主体性・引きの強さを見る。
- **挿絵・見せ場の画**: プロットの「絵になる一コマ」から、編集長が必要と判断した話だけ Codex の画像3役に回す。
- **章の終わり**: Codex `media-mix`（`media/arcs/<章>.md`）、idea-man と Codex `ideas` で次の章の案、series-architect が構成を見直す。`review/reviewer-stats.md` でレビュアーの入れ替えを判断する。

## 3. 本人の指摘を受けた時
1. 指摘の箇所を直す（指摘に答えるだけの文は足さない）。
2. 同じ型の指摘を二度受けないよう、`rules/style.md` に一般化して書く。機械で拾える型なら `codex/roles/rv-style.md` にも足す。
3. 確定済みの話に同じ型がないか、Codex `rv-style` で照合する。

## 判断の基準（編集長が decision.md で使う）
- 複数のレビュアーが同じ箇所を指摘したら、必ず直す。
- 1人だけの指摘は、読者の「次を読みたい」に効くかで決める。
- 設定・規約の違反（rv-continuity・rv-style）は全部直す。
- 指摘を消すためだけの説明文は足さない。読み手の価値が上がる直しだけをする。
