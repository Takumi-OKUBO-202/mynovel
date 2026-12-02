# org-judge — 組織の採点

**総合判定：要改善**  
**平均：3.42点（41点 ÷ 12軸）**  
**最低点：3点**（2 パッケージ、3 冒頭の掴み、7 文章の質、8 掲載・出版の規約適合、9 止める仕組み、10 改善ループ、12 実行可能性と本人の関与）

出荷基準は平均4.3以上かつ全軸4以上。採点対象は指定された運用資料・役割・スクリプトで、作品の出来や外部規約への実際の適合は未検証。

## 8. 掲載・出版の規約適合 — 3/5

- 根拠と不足 — `docs/gates.md:7,11,13,21–22` はG0で本文・画像・宣伝文の適合判定と本人確認を求め、G6では「`mk-platform` が規約 OK」を求める。`codex/roles/mk-platform.md:2–6` の入力はMuse報告で、出力は `concept/platform.md`。一方、`scripts/codex.sh:96–97` の打診前レビューは既存の `concept/platform.md` と作品資料を渡す。現行の規約・打診先・実際の制作工程に照らす入力と、今回の合否を返す出力が定義されていない。G4も通過記録を確認するだけなので、規定の改定や制作工程の変更、要申告の未対応が残ったまま読者に公開され得る。
- 修正 — `docs/gates.md` と `.claude/skills/episode/SKILL.md` に、G4で掲載先ごとの公式規定と申告対応を再確認する手順を入れる。`codex/roles/mk-platform.md` にG0の台帳作成とG6の打診先別再判定の入出力を指定し、G6の結果は指定されたレビュー出力へ書く。`scripts/codex.sh` の `review offer` で打診先、公式規定の参照情報、制作工程と申告記録を渡す。「要申告」は対応内容と本人確認を記録し、「合わない」「未確認」が残る対象への公開・打診を止める条件を両関門に明記する。

## 1. 市場適合 — 4/5

- 根拠と不足 — `codex/roles/market-auditor.md:2–4` は出典・取得日・母数・偏りを監査し、M番号を振る。`.claude/agents/series-architect.md:16` は「引けない主張は『仮説』」とし、`docs/gates.md:8` はG1でM番号を要求する。「条件付き」を引用したときの条件の保存と確認、仮説をG1でどこまで許すかが曖昧で、限られた媒体や期間の傾向を広い読者層の根拠と誤認できる。
- 修正 — `codex/roles/market-auditor.md` のM項目に適用媒体・調査期間・採用条件を持たせる。`codex/roles/dv-premise.md` と `docs/gates.md` に、企画の主要な市場主張ごとにM番号と適用範囲を照合し、未検証の仮説は検証方法と結果を `review/pitch/decision.md` に記す条件を加える。

## 2. パッケージ — 3/5

- 根拠と不足 — `.claude/agents/marketer.md:12–18` と `codex/roles/mk-package.md:3–8` は複数案を作り、一覧でのクリック判断から組み合わせを選ぶ。`docs/rubric.md:26` はG2を「一覧だけで評価」とするが、同席する `jd-screener` の役割は第1〜3話の本文まで要求する。`scripts/codex.sh:91–92` が渡す時点に本文は含まれず、本文だけを読む `rv-ranker`・`rv-newcomer` や企画書を求める `dv-premise` にも段階別の指示がない。表紙・サムネも審査時点では指示文になり得るため、実際の一覧で読者が見る組み合わせを確かめられない。
- 修正 — `codex/roles/jd-screener.md` にG2用の一覧だけの判定と2・5軸の分担を明記し、`scripts/codex.sh` では一覧素材を読める役をG2に割り当てる。`.claude/skills/kikaku/SKILL.md` と `docs/gates.md` に、表紙を載せる媒体では一覧相当の縮小画像を確認し、採用案と点数を `review/package/decision.md` に記録してから次工程へ進む手順を書く。

## 3. 冒頭の掴み — 3/5

- 根拠と不足 — `codex/roles/jd-screener.md:3–5` は冒頭3行と第3話末を別々に見る。`.claude/skills/episode/SKILL.md:12–14` も別集計を求めるが、`codex/roles/rv-chief.md:3–4` は「次を読むか」の平均一つだけを指定する。G3の `dv-story` は確定稿・プロット・全体構成を前提とし、`scripts/codex.sh:93–95` はパッケージと初稿を渡す。序盤で離れる読者と第3話まで読んで離れる読者を区別できず、冒頭で直すべき箇所が集計から落ち得る。
- 修正 — `codex/roles/jd-screener.md` とG3に入る読者役に、第1話冒頭3行の継続可否・理由と第3話末の継続意向を別欄で出す指示を加える。`codex/roles/rv-chief.md` で両欄の分母・欠測・根拠箇所を別々に示す。`codex/roles/dv-story.md` に初稿で判定するG3手順を設け、必要なプロットは `scripts/codex.sh` から当該役だけに渡す。

## 4. 連載の持続と完結 — 4/5

- 根拠と不足 — `.claude/agents/plotter.md:10–22` は毎話の引き・主人公の選択・3話連続の反復防止を指定し、`codex/roles/dv-story.md:3–8` は失速を指摘して止められる。`.claude/agents/series-architect.md:21–22` の「全体の到達点」だけでは、主人公の最終選択や回収必須の伏線が完結の設計に入ったか判定しづらい。`docs/gates.md:12` は「3話ごと・章の終わり」、`.claude/skills/episode/SKILL.md:28` は3の倍数だけで、端数で終わる章の失速を見落とせる。
- 修正 — `.claude/agents/series-architect.md` に最終対立・主人公の選択・回収必須の伏線・各巻から終幕へつながる変化を出力させる。`.claude/skills/episode/SKILL.md` に章の終端でのG5も明記し、`codex/roles/dv-story.md` に完結までの前提を損なう変更と未回収の伏線を照合する欄を設ける。

## 5. 独自性 — 4/5

- 根拠と不足 — `.claude/agents/series-architect.md:13–19` は一行コンセプトと類似作との距離を求め、`codex/roles/dv-premise.md:4–6` は「差別化が一言で言えなければ指摘」する。`codex/roles/rv-buyer.md:3–6` は作品固有の魅力を一言で返すが、`scripts/codex.sh:93–95` のG3には入らず、序盤で固有の魅力を感じた場面を企画時の差別化と照合する指示もない。設定上の違いがあっても、読者には見慣れた導入だけが残り得る。
- 修正 — `codex/roles/jd-screener.md` の「記憶に残る一点」に、どの選択・台詞・行動で伝わったかを加える。`codex/roles/rv-chief.md` で初見役が挙げた一点をそのまま残し、`docs/gates.md` のG3に、編集長が企画の差別化と実際に伝わった場面を照合する欄を設ける。`.claude/agents/series-architect.md` の必読入力に本人の核を記録した `media/author-notes.md` を加える。

## 6. キャラの魅力 — 4/5

- 根拠と不足 — `.claude/agents/setting-keeper.md:9–14` が欲しいものと口調を定義し、`codex/roles/art-director.md:2–4` がシルエットや配色を設計する。`codex/roles/rv-character.md:3–7` は好きになった台詞・行動を引用するが、`codex/roles/rv-chief.md:4–8` にその反応を採否へ結びつける欄がない。`.claude/skills/kikaku/SKILL.md:16` も検品後に作り直す条件を示さない。誰の台詞か分かりにくい箇所や見分けのつかない画像が、強みとして残したい描写と区別されないまま進み得る。
- 修正 — `codex/roles/rv-chief.md` に、惹かれたキャラと根拠の描写、話者を見失った箇所を各一件まで残す欄を設け、`docs/workflow.md` の改稿判断で保持する描写と直す箇所を指定する。`.claude/skills/kikaku/SKILL.md` に `art-checker` の合格画像を基準に採用し、作り直し判定なら仕様・画像を修正して再検品する手順を加える。

## 7. 文章の質 — 3/5

- 根拠と不足 — `codex/roles/rv-style.md:2–6` と `docs/workflow.md:46–49` は文体規約、AIらしい表現、本人の指摘を反映する手順を持つ。`.claude/skills/episode/SKILL.md:13–14,23–26` はG3から直接改稿・確定工程へ移るが、`scripts/codex.sh:93–95` のG3には `rv-style` がいない。機械確認も「機械で拾える禁止表記」の実行方法・異常終了時の扱いが未定義で、最も離脱に響く冒頭で反復表現や文体違反を見逃し得る。
- 修正 — `scripts/codex.sh` のG3に3話の `rv-style` 照合を組み込み、`codex/roles/rv-style.md` に話数付きで検査結果を返す形式を足す。`.claude/skills/episode/SKILL.md` と `docs/workflow.md` で、機械検査の対象と判定を定める。禁止表記が見つかった場合と検査自体に失敗した場合は修正・再検査まで確定を保留し、本人由来の文体ルールも通読時に照合する。

## 9. 止める仕組み — 3/5

- 根拠と不足 — `docs/gates.md:15–19` の「STOP は、編集長が単独で覆せない」は明確。一方、`docs/rubric.md:21–29` の関門別採点に対し、各役の出力に軸番号や重複採点の集約規則がなく、`codex/roles/rv-chief.md:3` は反対役と審査員がいる時だけ関門判定を行う。各審査員の「離れる」「通さない」等とSTOPの対応も未定義。`scripts/codex.sh:62–69` は並列実行の終了状態を使わず、非空ファイルだけを照合するので、役が途中で失敗して部分出力を残しても統合に進める。
- 修正 — `docs/gates.md` と `docs/rubric.md` で関門ごとの必須判定・軸の担当・同一軸の集約・原判定からGO／条件付き／STOP／保留への対応を一意にする。各審査役と `codex/roles/rv-chief.md` に軸番号、根拠、欠測、判定を出させる。組織レビューの統合にも `org-judge` の判定を載せる。`scripts/codex.sh` は並列処理の非ゼロ終了と必須出力欠落のどちらでも統合を止め、`.claude/skills/kikaku/SKILL.md` と `.claude/skills/episode/SKILL.md` は現在の成果物に対する通過記録がある場合だけ次段へ進むようそろえる。

## 10. 改善ループ — 3/5

- 根拠と不足 — `codex/roles/mk-analytics.md:3–7` は数字をもとに直す箇所を選び、1週間後に同じ指標で確認する。`docs/codex.md:30–34` は再発の記録とレビュアーの入れ替えを求めるが、`scripts/codex.sh:69` の統合入力と `codex/roles/rv-chief.md:2–10` に過去の判断・変更記録との照合がない。計測担当と結果を受けた次の判断も定まらず、読者の反応が改善したか追えないまま、採用数の多い指摘ばかり残り得る。
- 修正 — `docs/workflow.md` と `codex/roles/mk-analytics.md` に、公開後の計測担当・比較期間・母数・事前に決めた改善基準と、計測後の継続／再修正の記録を定める。`scripts/codex.sh` から統合役に照合対象の旧 `decision.md` または変更記録のパスを渡し、`codex/roles/rv-chief.md` に再発の記載条件を加える。`docs/codex.md` の役の見直しには、採用数とともに重大な見落としの防止、他役との重複、効果確認済みの指摘を使う。

## 11. 書籍化・コミカライズ適性 — 4/5

- 根拠と不足 — `.claude/agents/series-architect.md:19–22` は1巻の山場と表紙になる一枚を設計し、`codex/roles/rv-comic.md:3–6` と `codex/roles/media-mix.md:3–6` は見開き・約30ページの区切り・持ち込み資料を扱う。`docs/gates.md:13` のG6は編集者の判定・規約・本人承認を求めるが、`scripts/codex.sh:96–97` の入力には章ごとの媒体展開評価や画像資料がなく、提出資料の成果物と合格条件も明記されていない。打診先が実際に読む巻の区切りや漫画の見せ場が未検証のまま承認され得る。
- 修正 — `docs/workflow.md` にG6の持ち込み資料作成と照合の段を設け、`codex/roles/media-mix.md` に巻の区切り・完結までのあらすじ・キャラ資料・漫画初回の場面配分の出力先を指定する。`scripts/codex.sh` の `review offer` に作成した資料と章ごとの評価、見た目の正本を渡し、`docs/gates.md` で資料の充足と判定を通過条件に含める。

## 12. 実行可能性と本人の関与 — 3/5

- 根拠と不足 — `CLAUDE.md:12,33–39` と両スキルは本人が作品の核・第1話・章の山場を決めて記録する仕組みと呼び出しの上限を持つ。ただし `docs/codex.md:21` の実行例にある `run archivist HANDOFF.md …` は、`scripts/codex.sh:43` に従うと引き継ぎ台帳を起動前に削除する。`codex/roles/archivist.md:5–6` では台帳は更新対象。`scripts/codex.sh:14–18,23,36–37,55–61` の「実行せずに表示だけ」も、ログ用・出力用ディレクトリを作り、既存レビューを退避する。少ないやり直しで回す前提が崩れ、承認に必要な現在地や前回判断を見失い得る。
- 修正 — `docs/codex.md` の起動例を `.claude/skills/episode/SKILL.md:27` と同じ報告先に改め、`scripts/codex.sh` では試行表示をファイル操作より先に分岐させる。単独実行の既存出力は正常終了と新規出力を確認できるまで保持する。`.claude/skills/kikaku/SKILL.md`・`.claude/skills/episode/SKILL.md` では、本人が決めた原文の記録と適用先を承認時に確認する。`docs/codex.md` に、実行時間・再実行回数・有効な指摘を章末の役割見直しに使う手順を加える。
