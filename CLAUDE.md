# mynovel — 読者をワクワクさせ、書籍化・コミカライズまで届くWeb小説の編集部

なろう・カクヨムに連載するWeb小説を、一から企画して書き上げる。ゴールは、ランキングで読まれ、書籍化（ノベル化）とコミカライズの声がかかる作品にすること。ジャンル・題材は未定で、Muse の市場調査と文体調査の結果から決める。

**公開・投稿・応募・課金・外部サービスへの登録は、本人の承認なしに行わない。**

## 組織（誰が何をするか）

**Claude のトークンを節約するため、Codex に投げられる作業はすべて Codex に投げる（2026-12-02 本人指示）。** Claude に残すのは、作品の質を決める創作と編集長の判断だけ。レビュアーは Codex に多く置き、改善に使う。

### Claude 側（`.claude/agents/`）
| 担当 | 役割 | モデル |
|---|---|---|
| 編集長 | 進行・判断（`decision.md`）・最終の通読。Codex のレビューは `summary.md` だけ読む | 本体 |
| idea-man | 題材・設定・展開・見せ場のアイデアを大量に出す | sonnet |
| series-architect | 企画書・巻構成・タイトル | sonnet |
| setting-keeper | 世界観とキャラの正本 `bible/` | sonnet |
| plotter | 章と話のプロット（引き・山場・絵になる一コマ） | sonnet |
| **writer（執筆者）** | 本文の初稿と改稿 | sonnet |

### Codex 側（`codex/roles/`、呼び出しは `scripts/codex.sh`）
| 区分 | 役割 |
|---|---|
| **レビュアー（9人＋統合）** | `rv-editor` 担当編集／`rv-ranker` ランキング常連／`rv-character` キャラ好き／`rv-newcomer` ジャンル初心者／`rv-buyer` 書籍購入者（読者役4人は本文だけ読む）／`rv-continuity` 設定照合／`rv-style` 規約・AIっぽさ・誤字／`rv-emotion` 感情と体の描写／`rv-comic` コミカライズ担当／`rv-chief` 統合して `summary.md` と `rule-proposals.md` |
| 制作の補助 | `ideas` 対抗案／`market-auditor` Muse の調査の監査／`media-mix` 書籍化・コミカライズ評価／`archivist` 台帳とレビュアー成績の記録／`copywriter` あらすじ・タグ・告知文／`fixer` 誤字などの機械修正だけ本文に当てる |
| 画像 | `art-director` 見た目の正本と仕様書／`artist` 生成／`art-checker` 検品 |

### 市場調査
**Muse**（GitHub の `muse/` 経由）。監査は Codex `market-auditor`。

**分担の考え方**: 書く人（Claude）と読む人（Codex）を別のモデルにする。自分の書いた破綻は自分では見えない。レビュアーを観点ごとに分けて並行で読ませ、統合役が1枚にまとめるので、編集長は1枚読むだけで判断できる。

## モデル・トークン方針

- **opus は使わない。** Claude 側の創作は sonnet。読む・照合する・記録する・画像は Codex。編集長（本体）は Codex の `summary.md` と最終の通読だけを読む。
- **エージェント間で本文を渡さない。** ファイルパスを渡し、必要なファイルだけ読ませる。結果はファイルに書かせ、返答は「結論とファイルパス」だけにさせる。
- **1話あたりの Claude の呼び出し**: plotter 1回（直し1回まで）、writer 2回（初稿＋改稿）。Codex のレビューは プロット1回・初稿1回。指摘の再検証のために回し直さない（改稿後は編集長が通読して確定）。
- **Codex には役割ファイル（`codex/roles/`）とパスだけを渡す。** 依頼書を毎回書かない。手順は `docs/codex.md`。
- 同じファイルを読み直さない。直す時は差分で直す。

## 外部との受け渡し（GitHub 経由）

- **Muse**: 依頼は `muse/requests/`、Muse の成果は `muse/reports/`（Muse が書く。Claude 側は編集しない）。規約は `muse/README.md`。Muse に何か頼む時は、依頼書をファイルに置くだけで済ませず、**本人がそのまま Muse に貼れる依頼文を毎回チャットの返答に書く。**
- **Codex**: 入口は `AGENTS.md`（Codex が自動で読む）。役割は `codex/roles/`。セッション中はローカルで `scripts/codex.sh` から呼ぶ（並列可）。Codex クラウド（GitHub 接続済み）に回す時は依頼書を main に push し、本人が貼れる依頼文をチャットに出す。成果は PR で戻る。詳細は `docs/codex.md`。
- Muse と Codex クラウドが読むのは **main**。依頼書と、見せる資料は main に入れる。

## 進め方

1. **企画（`/kikaku`）**: Muse の調査 → Codex の監査 → idea-man と Codex の発想 → series-architect の企画書 → Codex のレビュー → **本人の承認** → setting-keeper の bible → Codex のキャラデザ → plotter の第1章。
2. **連載（`/episode`）**: 1話ずつ。プロットと初稿をそれぞれ Codex のレビュアーが読む。手順は `.claude/skills/episode/SKILL.md`。3話ごとに Codex で通し読み。
3. **章の節目**: Codex の `media-mix` が書籍化・コミカライズの視点で評価し、`copywriter` があらすじ・タグを更新する。レビュアーの成績（`review/reviewer-stats.md`）でレビュアーを入れ替える。

手順の詳細と成果物の一覧は `docs/workflow.md`。

## フォルダ

| 場所 | 中身 |
|---|---|
| `concept/` | `market.md`（監査済みの市場の結論）、`ideas.md`（アイデアの在庫）、`pitch.md`（企画書の正本） |
| `bible/` | 世界観・キャラ（1人1ファイル）・用語・時系列・伏線。**整合性はすべてここを正とする** |
| `plot/` | `series.md`（全体と巻構成）、`arcs/`（章）、`episodes/<NNN>.md`（話のプロット） |
| `manuscript/` | `draft/<NNN>.md`（初稿・改稿中）、`final/<NNN>.md`（確定稿） |
| `review/<NNN>/` | Codex レビュアーの指摘・`summary.md`・編集長の `decision.md`。`review/reviewer-stats.md` はレビュアーの成績 |
| `codex/roles/` | Codex の役割ファイル。`codex/briefs/` は特別な依頼の時だけ |
| `rules/` | 文体と書き方の規約（`style.md`）。Muse の文体調査の監査後に作る |
| `art/` | `briefs/`（画像の仕様書）、`images/`（生成画像）、`characters.md`（キャラの見た目の正本） |
| `media/` | 書籍化・コミカライズ資料、あらすじ・タグ、応募履歴 |
| `muse/` | Muse との受け渡し |
| `HANDOFF.md` | 今どこにいて、次に何をやるか。セッションの最初に読み、最後に更新する |

## 原則

- **最終的な出力は日本語。** 本人への報告・提案も日本語。
- **読者の「次が読みたい」を最優先にする。** 各話に引きを置き、主人公が自分で選んで動く場面を毎話作る。
- **書籍化・コミカライズを最初から意識する。** 1巻ぶん（約10万字）で区切りのつく構成、絵になる見せ場、見分けのつくキャラの見た目。
- **既存作品の再現をしない。** 特定作品の設定・キャラ・固有名をなぞらない。似ている作品があれば `concept/pitch.md` に「距離の取り方」を書く。
- **伏線は仕込んだら `bible/foreshadowing.md` に記録し、回収せずに終わらせない。**
- **本人の指摘は、直すだけでなく `rules/` に一般化して書く。** 同じ指摘を二度受けない。
