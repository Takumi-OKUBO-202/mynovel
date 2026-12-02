# 組織の採点

**総合判定は要改善。** 合計41点／60点、平均3.42点／5点（41÷12）。最低は3点で、軸2・3・4・7・8・9・12。出荷可の条件は平均4.3以上かつ全軸4以上。

`docs/rubric.md` の12軸について、指定された運用文書・役割定義・スクリプトから、審査に必要な入力、判定、次工程への引き継ぎがそろうかを採点した。スクリプトの確認範囲は静的照合と `bash -n` による構文確認。

### 8 掲載・出版の規約適合（3／5）

- **根拠と不足** — `docs/gates.md:7,11,13` はG0・G4・G6で規約確認を要求し、`codex/roles/mk-platform.md:10–12` は「対象版」ごとに判定する。しかし `codex/roles/archivist.md:6` が記録するのは「その話の作り方を1行」で、表紙・挿絵・宣伝文の制作履歴を台帳に入れる工程が揃っていない。G4・G6で、判定した版と実際に公開・提出する素材が同じか照合できない。
- **修正** — `docs/workflow.md` の画像・宣伝文の工程に、制作担当が素材別にパス・版・AI利用工程・本人の創作的変更を `media/production-log.md` に記録する手順を加える。`codex/roles/mk-platform.md` には提出先ごとの公式根拠・確認日と対象版を突き合わせ、資料不足や版違いを「未確認」で止める手順を明記する。`docs/gates.md` のG4・G6の判断記録には判定対象版と、必要な申告を完了した日を残す。

### 1 市場適合（4／5）

- **根拠と不足** — `codex/roles/market-auditor.md:2–4` は出典・母数・偏りを監査し、M番号に媒体・期間・採用条件を付ける。`.claude/agents/series-architect.md:16` は企画でM番号を引用させる。G1は「M番号を引いている」（`docs/gates.md:8`）ことを確認するが、条件付きの結論を企画の媒体・ジャンル・タグに当てはめてよいかを通過条件にしていない。
- **修正** — `codex/roles/dv-premise.md` に、企画の主張ごとにM番号・適用媒体・期間・採用条件を照合し、条件未充足の主張には保留理由を書く欄を加える。`docs/gates.md` のG1で、売りの根拠に使う条件付き結論は充足を記録し、仮説は検証方法まで残すよう定める。

### 2 パッケージ（3／5）

- **根拠と不足** — `.claude/agents/marketer.md:13–16` は複数のタイトル・あらすじと「表紙・サムネの指示」を用意し、`docs/gates.md:9` は表紙案を縮小表示で確認させる。一方、`.claude/skills/kikaku/SKILL.md:16` はG2の後に画像3役を回す。審査前に縮小できる表紙案を作り、タイトル・あらすじ・タグと組み合わせて比較する段取りがない。
- **修正** — `.claude/skills/kikaku/SKILL.md` でG2の前に一覧審査用の表紙案を作り、`.claude/agents/marketer.md` で4要素を候補IDごとに束ねる。`scripts/codex.sh` の `review package` で審査役へ候補ID付きの縮小画像を渡し、`codex/roles/jd-screener.md` でIDごとの「開きたい」点を返す。画像を確認できない候補は欠測にする。

### 3 冒頭の掴み（3／5）

- **根拠と不足** — `codex/roles/jd-screener.md:5–8` と `codex/roles/rv-chief.md:4` は冒頭3行と第3話末を分けて測る。`docs/gates.md:10` は「別々に通る」とするが、各評価の採点者・合格線が未定義で、同じ評点でも通過判断が割れる。さらに、G3の3話は初稿でつなぐ（`.claude/skills/episode/SKILL.md:12`）一方、writerの入力は「直前の話の確定稿」（`.claude/agents/writer.md:12`）で、通常の指示では第2・3話が必要な終幕を読めない。
- **修正** — `docs/gates.md` と `codex/roles/rv-chief.md` に、採点者・閾値・欠測時の判断をそろえて書く。例えば初見審査員の冒頭「読む」と第3話末4点以上をそれぞれ必須にする。`.claude/agents/writer.md` にはG3に限り直前の初稿の末尾を読む例外を明記する。

### 4 連載の持続と完結（3／5）

- **根拠と不足** — `.claude/agents/series-architect.md:21–22` は最終選択と回収必須の伏線、`.claude/agents/plotter.md:15,21` は毎話の引きと展開の反復防止を設計し、`codex/roles/dv-story.md:3–8` は失速を止める。ただしG5で `docs/rubric.md:28` の必須軸は「3・4・5・6・11」、担当の `codex/roles/jd-editor.md:11` と `codex/roles/jd-ranking.md:10` はともに「1・4・5・6・11」。冒頭・引きに関わる軸3の点が欠ける設計で、`docs/gates.md:12` は採点通過を明示していない。章末でも実行範囲は直近3話（`.claude/skills/episode/SKILL.md:28`）のため、その章全体での失速や伏線回収を判断できない。
- **修正** — 両審査員の役割をG5の必須軸にそろえ、軸3では当該範囲の冒頭と末尾の継続意欲を採点させる。`docs/gates.md` に採点通過を明記し、`.claude/skills/episode/SKILL.md` で定期回は直近3話、章末は章の開始話から終了話までを `review arc` に渡す。

### 5 独自性（4／5）

- **根拠と不足** — `.claude/agents/series-architect.md:17` は「似ている作品と、重ねない点」を企画に書かせ、`codex/roles/dv-premise.md:5` は人気作の型との違いを一言で言えるか問う。本人が作品の核を記録する工程もある（`.claude/skills/kikaku/SKILL.md:13`）。企画で認められた違いが、初見で読んだ第1〜3話にも届いたかを照合する工程がない。
- **修正** — `codex/roles/rv-chief.md` のG3統合で、`jd-screener` の「記憶に残る一点」を引用付きで残す。`.claude/skills/episode/SKILL.md` で編集長がその一点と企画書の差別化・本人の核を照合し、見えなかった違いと見せる場面をG3の判断に記録する。

### 6 キャラの魅力（4／5）

- **根拠と不足** — `.claude/agents/setting-keeper.md:11,19` は欲しいもの・口調・見た目を設定し、`codex/roles/art-director.md:2` はシルエットでの見分けを要求する。`codex/roles/rv-character.md:3–6` が初見で好意・話者・関係の変化を見る一方、`codex/roles/rv-chief.md:7` が明示的に拾うのは「惹かれたキャラ」と「話者を見失った箇所」。誰にも惹かれなかった場合や、関係の変化に低点が付いた場合の扱いが決まっていない。
- **修正** — `codex/roles/rv-character.md` に、惹かれた人物がいない場合の明示と、関係性の点数の根拠となった場面を必須にする。`codex/roles/rv-chief.md` に魅力が伝わらなかった箇所や低点の理由を残す欄を足し、編集長が台詞・選択・関係の進展のどこを直すか決められるようにする。

### 7 文章の質（3／5）

- **根拠と不足** — `codex/roles/rv-style.md:3–8` は文体・AIっぽい表現・表記と検査失敗を扱い、`docs/workflow.md:46–49` は本人の指摘を規約に戻す。確定前の機械検査（`.claude/skills/episode/SKILL.md:26`）で具体的なコマンドがあるのは「【要確認」の検索だけ。禁止表記の機械検査は入力形式・実行方法・エラー時の扱いが未定義で、改稿後に検査対象が増えても実行を確認できない。
- **修正** — `.claude/skills/kikaku/SKILL.md` で文体規約に機械検査用のパターンと対象範囲を定義させる。`.claude/skills/episode/SKILL.md` に改稿後の原稿を対象にする検査コマンドと、一致・一致なし・実行エラーの扱いを記し、実行結果を `decision.md` に残してから確定する。

### 9 止める仕組み（3／5）

- **根拠と不足** — `docs/gates.md:21–25` はSTOPの単独解除を禁じ、`scripts/codex.sh:81–90` は役割の失敗・空ファイルなら統合を中断する。ただしファイルが非空でも、判定や必須軸が欠けた結果は統合に渡る。`codex/roles/rv-chief.md:3` は「STOP が1人でもいれば結果は STOP」とする一方、`docs/gates.md:15–19` に組織の「要改善／出荷可」の対応がなく、通常レビューと組織審査を同じ形式で統合する（`scripts/codex.sh:122–123`）。また `.claude/skills/episode/SKILL.md:28` はG5の条件付きで再開を許し、G5の「GO」要件（`docs/gates.md:12`）と食い違う。
- **修正** — `docs/gates.md` で各関門の必須判定・評点・例外承認と条件付き時の再開条件を定義し、`.claude/skills/episode/SKILL.md` を合わせる。`codex/roles/rv-chief.md` で不明な判定語や欠測は保留とし、組織審査は12軸の採点と原判定をそのまま記録する手順を定める。`scripts/codex.sh` は統合直前に必須欄の有無を確認し、欠けた役割と欄を報告する。

### 10 改善ループ（4／5）

- **根拠と不足** — `codex/roles/mk-analytics.md:3–7` は数字から修正箇所を選び、改善とみなす基準を先に決めて1週間後に測り直す。`docs/codex.md:30–35` は重複・効果・所要時間と本人または対象読者の事前読みによる点検を定めるが、`codex/roles/archivist.md:4` の成績表の記録は「指摘数・採用数」だけ。指摘と変更後の効果を結び付けられず、章末の入れ替え判断に必要な材料が残らない。
- **修正** — `codex/roles/archivist.md` で、指摘ID・指摘元・固有／重複・所要時間・変更記録への参照を成績表に書くよう定める。`codex/roles/mk-analytics.md` で再測定の結果と比較対象を同じ変更記録に追記し、比較できないときは欠測理由を残す。章末の判断は `docs/codex.md` の手順に沿って記録する。

### 11 書籍化・コミカライズ適性（4／5）

- **根拠と不足** — `.claude/agents/series-architect.md:19–22` と `codex/roles/rv-comic.md:3–6` が巻の山場・一枚絵・漫画1話の区切りを設計と本文の両方で扱う。`codex/roles/media-mix.md:8–9` はG6用の四つの資料を指定するが、`docs/workflow.md` と `docs/gates.md:13` からは資料作成と `review offer` 内での審査で `media-mix` の出力をどう切り替えるか分からない。`codex/roles/jd-screener.md:3,9` の本文モードはG3として軸3・5・6・7を採点するため、G6で求められる審査員の一人がG6の方式で採点できない。
- **修正** — `docs/workflow.md` にG6の資料作成、生成済み資料の審査、本人の承認を順に明記し、`codex/roles/media-mix.md` で作成時の書き先と審査時の入力・判定を指定する。`scripts/codex.sh` からG6の `jd-screener` に確定した冒頭3話とパッケージを明示して渡し、同役割と `docs/rubric.md` に審査員別の担当軸をそろえて書く。

### 12 実行可能性と本人の関与（3／5）

- **根拠と不足** — `CLAUDE.md:5,12,33–39` と `.claude/skills/episode/SKILL.md:11,18,26` は本人の決めた核・選択・台詞の記録、確定前の照合、外部公開時の承認を組み込む。一方、`AGENTS.md:15` の「対象の本文以外を読まない」4役のうち、`scripts/codex.sh:105,112,114` はプロットに `rv-ranker`、企画書に `rv-ranker` と `rv-buyer`、パッケージに `rv-ranker` と `rv-newcomer` を呼ぶ。通常の話でも「読者役4人の『次を読むか』」（`.claude/skills/episode/SKILL.md:33`）を直接採点するのは `rv-ranker` だけ。役割の出力がそろっても、必要な指標を得る費用対効果を確かめられない。
- **修正** — `scripts/codex.sh` の企画・プロット・パッケージのパネルを、各段の入力を読める既存役で構成し、`docs/codex.md` に実行構成を反映する。本文レビューでは4役の定義に共通の「次を読むか」1〜5と引用根拠を置き、`codex/roles/rv-chief.md` で回答数・欠測を残す。`scripts/codex.sh` に実行時間と再実行回数を記録する処理を足し、`docs/codex.md` で章末に固有の有効指摘と必要だった時間を突き合わせて通常回の構成を見直す。
