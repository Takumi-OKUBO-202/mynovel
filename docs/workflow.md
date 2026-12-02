# 進め方の詳細

`codex.sh` は `scripts/codex.sh`。Codex の役割は `codex/roles/`。

## 1. 企画（`/kikaku`）

| 段 | 担当 | 出力 |
|---|---|---|
| 0 | Muse（掲載規約・出版側の AI 方針）→ Codex `mk-platform` → **G0・本人の確認** | `concept/platform.md` |
| 1 | Muse（市場・文体） | `muse/reports/market/`、`muse/reports/style/` |
| 2 | Codex `market-auditor` | `concept/market.md`（採用・条件付きだけ。結論に M 番号）、`concept/style-findings.md` |
| 3 | 編集長＋本人 | `rules/style.md`（文体の規約） |
| 4 | idea-man（sonnet） | `concept/ideas.md` |
| 5 | Codex `ideas` | `concept/ideas-codex.md` |
| 6 | 編集長＋本人 | 推し案を選ぶ。**本人が作品の核を一言で書く（`media/author-notes.md`）** |
| 7 | series-architect（sonnet） | `concept/pitch.md`、`plot/series.md` |
| 8 | Codex `review pitch`（G1。反対役・審査員を含む9人） | `review/pitch/summary.md` |
| 9 | series-architect（1回だけ直す） → **本人の承認** | GO／直す |
| 10 | setting-keeper（sonnet） | `bible/` 一式 |
| 10b | marketer → Codex `review package`（G2） | `media/package.md` |
| 11 | Codex `art-director` → `artist` → `art-checker` | `art/characters.md`、`art/images/characters/` |
| 12 | plotter（sonnet） | `plot/arcs/01.md`、`plot/episodes/001〜003.md` |

## 2. 連載（`/episode <NNN>`）

| 段 | 担当 | 出力 |
|---|---|---|
| 1 | plotter（sonnet、プロットが無い時だけ） | `plot/episodes/<NNN>.md` |
| 2 | Codex `review plot <NNN>`（4人） | `review/<NNN>/plot/summary.md` |
| 3 | 編集長（summary だけ読み、必要なら plotter に1回直させる） | — |
| 4 | writer（sonnet、初稿） | `manuscript/draft/<NNN>.md` |
| 5 | Codex `review episode <NNN>`（暫定の5人＋統合） | `review/<NNN>/summary.md`、`rule-proposals.md` |
| 6 | 編集長（summary だけ読む） | `review/<NNN>/decision.md`（直す項目・指摘元・機械修正・採用するルール案） |
| 7 | Codex `fixer`（機械修正） → writer（sonnet、改稿1回） | `manuscript/draft/<NNN>.md` |
| 8 | 編集長が通読して確定 | `manuscript/final/<NNN>.md` |
| 9 | Codex `archivist` | `bible/` の台帳、`review/reviewer-stats.md`、`HANDOFF.md` |
| 10 | Codex `copywriter`（公開する時だけ） | `media/copy.md` |

- **第1〜3話**: 3話の初稿を揃えて `review opening 001 003`（G3）→ 3話まとめて確定。本人が第1話の選択と台詞を決める。
- **3話ごと（G5）**: Codex `review arc`（確定稿＋プロット＋全体構成を、8人で）。単調さ・主人公の主体性・引きの強さ・失速を見る。STOP は次の執筆を保留する。
- **初回の公開前（G4）**: ストック・G0〜G3 の記録・本人の一手・本人の承認を確認する。公開は本人が行う。
- **公開後**: 本人が貼った数字を `mk-analytics` が診断し、直した変更を `media/metrics/changes.md` に記録、1週間後に同じ指標で効果を確かめる。
- **挿絵・見せ場の画**: プロットの「絵になる一コマ」から、編集長が必要と判断した話だけ Codex の画像3役に回す。
- **章の終わり**: Codex `media-mix`（`media/arcs/<章>.md`）、idea-man と Codex `ideas` で次の章の案、書籍1巻の区切りと漫画のページ配分の指摘の反映先を `decision.md` に記録、series-architect が構成を見直す。`review/reviewer-stats.md` でレビュアーの入れ替えを判断する。

## 3. 本人の指摘を受けた時
1. 指摘の箇所を直す（指摘に答えるだけの文は足さない）。
2. 同じ型の指摘を二度受けないよう、`rules/style.md` に一般化して書く。機械で拾える型なら `codex/roles/rv-style.md` にも足す。
3. 確定済みの話に同じ型がないか、Codex `rv-style` で照合する。

## 判断の基準（編集長が decision.md で使う）
- 複数のレビュアーが同じ箇所を指摘したら、必ず直す。
- 1人だけの指摘は、読者の「次を読みたい」に効くかで決める。
- 設定・規約の違反（rv-continuity・rv-style）は全部直す。
- 指摘を消すためだけの説明文は足さない。読み手の価値が上がる直しだけをする。
