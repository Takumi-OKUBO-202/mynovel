# 組織の採点

## 8. 賞の規約適合 — 2/5

- **根拠・不足**　`docs/gates.md:7,13,17,21` は「応募する賞の規定（特に AI 利用規定）を確認済み」を G0 の条件とし、疑いがある間は公開・応募を止める。ところが `docs/workflow.md:5–20` と `.claude/skills/kikaku/SKILL.md:8–16` は賞の確認と本人の応募先決定を経ずに企画を進められる。`codex/roles/dv-award.md:2` の入力は企画書・確定稿などを前提とし、企画前の G0 では揃わない。応募前も `scripts/codex.sh:82–83` は `concept/awards.md` を読む審査役と、同ファイルを更新する `mk-contest` を並列に回し、更新元の Muse 報告を渡していない。審査時点の規約と応募する版の組み合わせを確定できず、AI 利用や既発表条件に疑義が残ったまま進む経路がある。
- **修正**　`.claude/skills/kikaku/SKILL.md` と `docs/workflow.md` の企画冒頭に、`mk-contest` の調査、G0 用の `dv-award` 判定、応募先の本人決定を順に入れる。`codex/roles/mk-contest.md` に公式要項の該当箇所・確認日・実際のAI利用工程と申告要否の照合を、`codex/roles/dv-award.md` に G0 用入力（規約と制作計画）と G6 用入力（最新の規約と提出版全体）を定義する。`scripts/codex.sh` の G6 は規約を先に再確認して版を固定し、審査役にはその版と提出稿を渡す。`docs/gates.md` に字数・完結・期間・既発表・AI利用／申告の照合結果と本人の承認を `decision.md` に残す手順を加える。

**総合判定　要改善**。平均 **3.42/5**（41点 ÷ 12軸）。最低は **賞の規約適合（2/5）**。出荷可の条件は平均4.3以上かつ全軸4以上。採点は指定範囲の組織設計と運用経路に基づく。

## 1. 市場適合 — 4/5

- **根拠・不足**　`codex/roles/market-auditor.md:2–4` は出典・母数・偏りを主張ごとに監査し、`.claude/agents/series-architect.md:16` は「市場の結論のどれに乗るか」を企画書に求める。`codex/roles/dv-premise.md:7` が企画の根拠を再点検する。一方、`docs/workflow.md:10` は「採用・条件付きだけ」を次工程に渡し、条件を誰がいつ解消するかを定めていない。未解消のタグ傾向も企画の根拠に使えてしまう。
- **修正**　`codex/roles/market-auditor.md` に根拠ごとの識別子と条件・解消状況を記録させ、`.claude/agents/series-architect.md` の企画書で使ったジャンル・タグの根拠をその識別子に結び付ける。`docs/gates.md` の G1 で、未解消の根拠に依存する案は再調査か企画変更に戻す。

## 2. パッケージ — 3/5

- **根拠・不足**　`.claude/agents/marketer.md:12–18` はタイトル5案以上・あらすじ2案・タグ・表紙指示を、`codex/roles/mk-package.md:3–8` は一覧での見え方と推奨案の選定を求める。`CLAUDE.md:49` には「marketer のパッケージ（G2）」があるが、`docs/workflow.md:15–20` と `.claude/skills/kikaku/SKILL.md:14–17` では起動・選定が抜ける。`scripts/codex.sh:77–78` の G2 には本文が渡らず、本文専用の `rv-ranker`・`rv-newcomer` と、第1〜3話も読む `jd-screener` を同じ入力で呼ぶ。
- **修正**　`docs/workflow.md` と `.claude/skills/kikaku/SKILL.md` に、企画承認後の `marketer` → 表紙案を含む一覧表示での比較 → `review package` → 編集長による採用案記録を明記する。`codex/roles/jd-screener.md` にパッケージだけで「読みたい」を採点する G2 手順を置き、`scripts/codex.sh` の G2 はその入力で評価できる役だけを呼ぶ。

## 3. 冒頭の掴み — 3/5

- **根拠・不足**　`.claude/agents/writer.md:17` の「冒頭3行で掴む」を `codex/roles/jd-screener.md:2–7` と `codex/roles/rv-ranker.md:4–7` が点検する。`docs/gates.md:10` には `review opening 001 003` があるが、`.claude/skills/episode/SKILL.md:14–19` は各話の初稿レビューから確定に進み、3話揃った時点の G3 判定を呼ばない。下読みが3話通して読む前に、冒頭を確定できる。
- **修正**　`.claude/skills/episode/SKILL.md` に第1〜3話を暫定稿として揃え、`review opening 001 003` と判定記録を済ませてから3話を確定する経路を加える。`scripts/codex.sh` は3話とパッケージの版を明示し、読者役には3話の本文だけを渡す。`codex/roles/rv-chief.md` に第1話の冒頭3行の判定と第3話末の継続意向を別々に集約させる。

## 4. 連載の持続と完結 — 4/5

- **根拠・不足**　`.claude/agents/plotter.md:9–22` は各話の引き・選択・伏線と展開の反復を扱い、`.claude/agents/series-architect.md:21–22` は全体の到達点と巻ごとの山場を扱う。`codex/roles/dv-story.md:2–8` と `docs/gates.md:12` は章の失速を止められる設計だが、`scripts/codex.sh:72–74` が渡すのは確定稿のみで、`dv-story` が求める対応プロットと全体構成が含まれない。中盤の変更が結末や回収予定を壊すかを、その資料で判断できない。
- **修正**　`.claude/agents/series-architect.md` の全体構成に中盤の転換点・最終話で決着する問い・回収する主要伏線を置く。`scripts/codex.sh` の `arc` で `dv-story` に対応プロットと全体構成を渡し、`.claude/skills/episode/SKILL.md` では G5 判定と次章への反映を記録してから次の執筆へ進む。

## 5. 独自性 — 4/5

- **根拠・不足**　`.claude/agents/series-architect.md:13–17` は一行コンセプトと「類似作品との距離」を要求し、`codex/roles/dv-premise.md:5` は違いを一言で言えるか問う。`scripts/codex.sh:75–76` は G1 に反対役を呼ぶが、`.claude/skills/kikaku/SKILL.md:14–16` は企画を1回直して本人承認に進み、指摘された類似性を改稿版で点検する手順がない。
- **修正**　`codex/roles/dv-premise.md` に「定番の型・本作固有の違い・その違いで生まれる場面」を一組で示させる。`.claude/skills/kikaku/SKILL.md` と `docs/gates.md` に、差別化が通過条件になった場合は改稿箇所と条件の照合結果を `decision.md` に記録してから G1 を閉じる手順を加える。

## 6. キャラの魅力 — 4/5

- **根拠・不足**　`.claude/agents/setting-keeper.md:11,19` は欲しいもの・口調・見た目を正本に持ち、`codex/roles/art-director.md:2` はシルエットの見分けまで設計する。`codex/roles/rv-character.md:3–6` は設定を知らずに台詞・行動から魅力を判断するが、`scripts/codex.sh:79–81` の G3 パネルにいない。各話で指摘が出ても、3話通して誰を好きになったかを冒頭の確定判断に使う項目がない。
- **修正**　`scripts/codex.sh` の G3 に `rv-character` を本文のみで参加させる。`codex/roles/rv-character.md` に「惹かれた人物がいない」「欲しいもの・口調が本文から判別できない」場合も該当箇所を報告する手順を置き、`codex/roles/rv-chief.md` で初登場から第3話までの改稿項目に反映する。

## 7. 文章の質 — 4/5

- **根拠・不足**　`codex/roles/rv-style.md:2–6` は規約とAIらしい表現を具体的に照合し、`.claude/skills/episode/SKILL.md:15–17` は機械修正・改稿・通読をつなぐ。`docs/workflow.md:41–44` は本人の指摘を文体規約へ反映する。文体監査の出力先は `codex/roles/market-auditor.md:3` で `concept/style-findings.md` だが、`.claude/skills/kikaku/SKILL.md:10–11` の呼び出し例は全報告を `concept/market.md` へ渡す形で、文体規約の根拠の置き場が曖昧になる。改稿後に指定表記や `【要確認】` の残件を照合する手順もない。
- **修正**　`.claude/skills/kikaku/SKILL.md` に文体報告の監査を `concept/style-findings.md` へ出力し、本人が確認する `rules/style.md` の案へ反映する手順を置く。`codex/roles/fixer.md` に適用箇所と同型の残件を報告させ、`.claude/skills/episode/SKILL.md` の確定前に指定表記と未解消の `【要確認】` を機械的に照合する。

## 9. 止める仕組み — 3/5

- **根拠・不足**　`docs/gates.md:15–18` は STOP の上書きに理由と本人承認を求め、`codex/roles/rv-chief.md:3` は「STOP が1人でもいれば結果は STOP」と定める。`scripts/codex.sh:51–57` は個別審査の失敗で統合を止めず、成功は Codex の終了コードだけで扱う。`dv-award` だけを失敗させた模擬実行では `rv-chief` が呼ばれ、パネルは終了コード0だった。必須審査の欠落や同一フォルダの前回結果で判断するおそれがある。`docs/rubric.md:21` の「全軸3以上」も、`codex/roles/rv-chief.md:3` の平均点だけでは確認できない。
- **修正**　`scripts/codex.sh` は審査一式を実行単位で識別し、必須役の失敗・出力欠落時は統合せず、今回の成果物一覧を渡す。`codex/roles/rv-chief.md` と `docs/gates.md` に欠測時の判定保留、審査員の点を作品の各軸へ対応させる方法、最低点の明示、STOP 後の条件照合と承認の記録を加える。

## 10. 改善ループ — 3/5

- **根拠・不足**　`codex/roles/mk-analytics.md:3–6` は離脱を診断し、1週間の測定指標と改善基準を事前に決める。`CLAUDE.md:51` の「どれを直すか決める」以降、変更を実施して同じ条件で再測定する手順は `docs/workflow.md` にない。レビュアーについても `docs/codex.md:27–28` は指摘数・採用数で交代を判断するが、`.claude/skills/episode/SKILL.md:15` の `decision.md` は採用した指摘中心で、`codex/roles/archivist.md:4` が集計する全指摘数の取得元が定まらない。
- **修正**　`docs/workflow.md` に診断 → 修正担当・対象版・変更前の指標を記録 → 1週間後に再測定 → 採否判断の手順を入れる。`codex/roles/rv-chief.md` に指摘と指摘元の一覧を、`codex/roles/archivist.md` にその一覧と `decision.md` を照合する集計手順を置く。`docs/codex.md` の章末判断には指摘が実際の改善につながった事例も使う。

## 11. 書籍化・コミカライズ適性 — 4/5

- **根拠・不足**　`.claude/agents/series-architect.md:19–22` は約10万字の巻の山場と表紙、`.claude/agents/plotter.md:16` は「1ページ使える場面」を設計する。`codex/roles/media-mix.md:3–4` と `codex/roles/rv-comic.md:3–6` は巻・漫画1話の区切りや画面の見やすさを検討する。`docs/workflow.md:39` は章末で評価するが、巻の区切りや漫画のページ配分の指摘を誰がどこに反映したら完了かが定まらない。
- **修正**　`.claude/agents/series-architect.md` の巻構成に概算字数・巻末で決着する出来事・続刊への引きを記録させる。`codex/roles/media-mix.md` に見せ場1つのページ配分と必要な場面の整理を求め、`docs/workflow.md` に章末での採否と `plot/series.md`・対象プロットへの反映先を記録する段を置く。

## 12. 実行可能性 — 3/5

- **根拠・不足**　`CLAUDE.md:33–39` は呼び出し回数とモデルを絞り、`.claude/skills/kikaku/SKILL.md:11–15` は本人の文体確認・企画選択・承認を組み込む。`scripts/codex.sh:4,30–38` の `run` は「役割 → 出力先 → 対象」だが、`docs/codex.md:17` と `.claude/skills/episode/SKILL.md:18` の `run archivist HANDOFF.md ...` は `HANDOFF.md` を出力先へ割り当て、更新対象と実行結果の置き場が重なる。`docs/workflow.md:37` の通し読みは5人とある一方、`scripts/codex.sh:74` は8役を起動する。`docs/gates.md:11` の G4 はストックと本人承認を必須にするが、`docs/workflow.md:35–39` では公開前に条件を確認する段がない。
- **修正**　`docs/codex.md` と `.claude/skills/episode/SKILL.md` の例を、`review/<NNN>/archivist.md` を出力先にして `HANDOFF.md`・確定稿・プロット・判断記録を対象に渡す形へ統一する。`codex/roles/archivist.md` に更新先と結果報告先を明記する。`docs/workflow.md` に G4 の確認（`media/package.md` の予定ストックと確定稿の本数、G3 の通過記録、本人承認）を置く。同ファイルのパネル人数を実装と合わせ、章末に呼び出し数・作業時間と採用した指摘を照合する。
