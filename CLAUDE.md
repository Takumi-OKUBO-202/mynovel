# mynovel — 読者をワクワクさせ、書籍化・コミカライズまで届くWeb小説の編集部

なろう・カクヨムに連載するWeb小説を、一から企画して書き上げる。ゴールは、ランキングで読まれ、書籍化（ノベル化）とコミカライズの声がかかる作品にすること。ジャンル・題材は未定で、Muse の市場調査と文体調査の結果から決める。

**公開・投稿・応募・課金・外部サービスへの登録は、本人の承認なしに行わない。**

## 組織（誰が何をするか）

| 担当 | 役割 | 実体 | モデル |
|---|---|---|---|
| 編集長 | 全体の進行・判断・最終の読み。依頼書を書き、結果をまとめて決める | Claude Code 本体（このセッション） | — |
| 市場調査 | なろう・カクヨムのランキング・タグ・読者の声・文体の調査 | **Muse**（GitHub の `muse/` 経由） | — |
| market-analyst | Muse の調査を監査し、使える結論だけを `concept/market.md` に入れる。Muse への依頼書を書く | `.claude/agents/` | sonnet |
| idea-man | 題材・設定・展開・見せ場のアイデアを大量に出す（削らない） | `.claude/agents/` | sonnet |
| **Codex（発想）** | idea-man とは別のモデルの目で、対抗案・ひねり案を出す | Codex | GPT（effort: medium） |
| series-architect | 企画書（一行コンセプト・読者への約束・売り・巻構成・タイトル）を作る | `.claude/agents/` | sonnet |
| setting-keeper | 世界観・キャラ・用語の正本 `bible/` を設計し、矛盾を出さない | `.claude/agents/` | sonnet |
| plotter | 章と話ごとのプロット（引き・山場・絵になる一コマ）を作る | `.claude/agents/` | sonnet |
| **writer（執筆者）** | 本文の初稿と改稿 | `.claude/agents/` | sonnet |
| **Codex（編集者）** | 書き手と別のモデルの目で、初稿を初見で読み、編集の指摘を出す。本文は書き換えない | Codex | GPT（effort: medium） |
| first-readers | 初見の読者パネル（4人）。面白さ・引き・離脱する箇所を出す | `.claude/agents/` | haiku |
| proofreader | 設定の矛盾・誤字・規約違反の機械的な照合 | `.claude/agents/` | haiku |
| archivist | 確定後に時系列・伏線・用語の台帳を更新する | `.claude/agents/` | haiku |
| visual-director | キャラデザ・表紙・挿絵・コミカライズ用の画の仕様と生成プロンプトを作り、出来た画像を検品する | `.claude/agents/` | sonnet |
| **Codex（画像）** | visual-director の仕様書から画像を生成する | Codex（image_generation） | GPT（effort: low） |
| media-mix-producer | 書籍化・コミカライズの視点で企画と章を評価し、巻の区切り・見せ場・持ち込み資料を作る | `.claude/agents/` | sonnet |
| copywriter | 各話のあらすじ・タグ・後書き・告知文 | `.claude/agents/` | haiku |

**分担の考え方**: 書く人と直す人を別のモデルにする（自分の書いた破綻は自分では見えない）。本文の執筆は日本語の文章が得意な Claude、編集の初見読みと画像生成は Codex。発想は両方から出して幅を取る。

## モデル・トークン方針

- **opus は使わない。** 判断・執筆・設計は sonnet、照合・記録・読者パネルは haiku。編集長（本体）は読む量を最小にし、重い読みはエージェントに渡す。
- **エージェント間で本文を渡さない。** ファイルパスを渡し、必要なファイルだけ読ませる。結果はファイルに書かせ、返答は「結論とファイルパス」だけにさせる。
- **1話あたりの呼び出し上限**: writer 2回（初稿＋改稿）、Codex 編集 1回、first-readers 1回、proofreader 1回、archivist 1回。指摘の再検証のために回し直さない（改稿後は編集長が通読して確定）。
- **Codex はファイルを読みに行かせる。** 依頼書（`codex/briefs/`）に読むファイルと出力先を書き、プロンプトは短くする。手順は `docs/codex.md`。
- 同じファイルを読み直さない。直す時は差分で直す。

## 外部との受け渡し（GitHub 経由）

- **Muse**: 依頼は `muse/requests/`、Muse の成果は `muse/reports/`（Muse が書く。Claude 側は編集しない）。規約は `muse/README.md`。Muse に何か頼む時は、依頼書をファイルに置くだけで済ませず、**本人がそのまま Muse に貼れる依頼文を毎回チャットの返答に書く。**
- **Codex**: 入口は `AGENTS.md`（Codex が自動で読む）。依頼書は `codex/briefs/`。セッション中はローカルで `scripts/codex-run.sh` から呼ぶ。Codex クラウド（GitHub 接続済み）に回す時は依頼書を main に push し、本人が貼れる依頼文をチャットに出す。成果は PR で戻る。詳細は `docs/codex.md`。
- Muse と Codex クラウドが読むのは **main**。依頼書と、見せる資料は main に入れる。

## 進め方

1. **企画（`/kikaku`）**: Muse の調査 → market-analyst の監査 → idea-man と Codex の発想 → series-architect の企画書 → media-mix-producer の評価 → **本人の承認** → setting-keeper の bible → visual-director と Codex のキャラデザ → plotter の第1章。
2. **連載（`/episode`）**: 1話ずつ。手順は `.claude/skills/episode/SKILL.md`。3話ごとに first-readers と Codex で通し読み。
3. **章の節目**: media-mix-producer が書籍化・コミカライズの視点で章を評価し、copywriter があらすじ・タグを更新する。

手順の詳細と成果物の一覧は `docs/workflow.md`。

## フォルダ

| 場所 | 中身 |
|---|---|
| `concept/` | `market.md`（監査済みの市場の結論）、`ideas.md`（アイデアの在庫）、`pitch.md`（企画書の正本） |
| `bible/` | 世界観・キャラ（1人1ファイル）・用語・時系列・伏線。**整合性はすべてここを正とする** |
| `plot/` | `series.md`（全体と巻構成）、`arcs/`（章）、`episodes/<NNN>.md`（話のプロット） |
| `manuscript/` | `draft/<NNN>.md`（初稿・改稿中）、`final/<NNN>.md`（確定稿） |
| `review/<NNN>/` | その話の編集指摘・読者パネル・照合・編集長の判断 |
| `rules/` | 文体と書き方の規約（`style.md`）。Muse の文体調査の監査後に作る |
| `art/` | `briefs/`（画像の仕様書）、`images/`（生成画像）、`characters.md`（キャラの見た目の正本） |
| `media/` | 書籍化・コミカライズ資料、あらすじ・タグ、応募履歴 |
| `muse/` | Muse との受け渡し |
| `codex/briefs/` | Codex への依頼書 |
| `HANDOFF.md` | 今どこにいて、次に何をやるか。セッションの最初に読み、最後に更新する |

## 原則

- **最終的な出力は日本語。** 本人への報告・提案も日本語。
- **読者の「次が読みたい」を最優先にする。** 各話に引きを置き、主人公が自分で選んで動く場面を毎話作る。
- **書籍化・コミカライズを最初から意識する。** 1巻ぶん（約10万字）で区切りのつく構成、絵になる見せ場、見分けのつくキャラの見た目。
- **既存作品の再現をしない。** 特定作品の設定・キャラ・固有名をなぞらない。似ている作品があれば `concept/pitch.md` に「距離の取り方」を書く。
- **伏線は仕込んだら `bible/foreshadowing.md` に記録し、回収せずに終わらせない。**
- **本人の指摘は、直すだけでなく `rules/` に一般化して書く。** 同じ指摘を二度受けない。
