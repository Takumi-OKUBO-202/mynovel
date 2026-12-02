#!/usr/bin/env bash
# Codex に役割を渡して実行する（codex exec を直接使う。並列実行できる）。
#
#   scripts/codex.sh run <役割> <出力先> <対象...>
#   scripts/codex.sh review episode <NNN> [--full]  既定は暫定の5人。--full で全役（docs/cadence.md）
#   scripts/codex.sh review plot <NNN>              書く前のプロットを4人で読み、統合
#   scripts/codex.sh review arc <NNN> <NNN>         G5 章のまとまり: 確定稿の通し読み＋プロットと全体構成、統合
#   scripts/codex.sh review pitch                   G1 企画: 企画書と全体構成（9人。反対役・審査員を含む）、統合
#   scripts/codex.sh review package                 G2 パッケージ: 一覧に出る情報だけ（5人）、統合
#   scripts/codex.sh review opening <NNN> <NNN>     G3 冒頭: 第1〜3話の確定前（8人。審査員・反対役・文体）、統合
#   scripts/codex.sh review offer                   G6 書籍化・コミカライズの打診前（6人）、統合
#   scripts/codex.sh review org                     組織の採点（org-judge・dv-org）、統合
#   scripts/codex.sh consult <consult/…md>          決める前の相談。相談者(counsel)が、正しいか・他にないか・もっと良い方法・例外を返す（<ファイル>.counsel.md）
#   scripts/codex.sh respond <レビューのフォルダ>   レビューへの対応: 原因→対策→対策への反対→決定の下書き（docs/review-response.md）
#   scripts/codex.sh verify <レビューのフォルダ> <修正したファイル...>   修正を、直した人とは別の役が検証し、台帳に反映
#
# 役割の中身は codex/roles/<役割>.md。結果は出力先に書かれ、ログは .codex-logs/。
# 同時実行数は CODEX_PAR（既定 5）。CODEX_DRY=1 で、ファイルに触れず表示だけ。
#
# 安全策:
#  - 読者役（rv-ranker・rv-character・rv-newcomer・rv-buyer・jd-screener）には本文（texts）だけを渡す。
#    設定・プロット・企画書などの資料（extras）は他の役にだけ渡す。
#  - review の前に、同じフォルダの前回の結果を <フォルダ>/_old/<日時>/ に退避する
#    （decision*.md は編集長の判断記録なので退避しない）。古い GO が混ざらない。
#  - 役割が1つでも失敗・欠測なら統合せず、非ゼロで終了する（判断は保留）。
#  - 単独実行は、成功するまで既存の出力を保持し、失敗したら元に戻す。
set -uo pipefail

ROOT="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
cd "$ROOT"
mkdir -p .codex-logs
PAR="${CODEX_PAR:-5}"
READERS="rv-ranker rv-character rv-newcomer rv-buyer jd-screener"

effort_of() {
  case "$1" in
    rv-ranker|rv-character|rv-newcomer|rv-buyer|rv-comic|copywriter|archivist|fixer|artist|jd-screener) echo low ;;
    *) echo medium ;;
  esac
}

run_one() {  # role out targets...
  local role="$1" out="$2"; shift 2
  [ -f "codex/roles/$role.md" ] || { echo "役割がありません: $role" >&2; return 1; }
  if [ "${CODEX_DRY:-}" = 1 ]; then echo "DRY  $role -> $out | 対象: $*"; return 0; fi
  mkdir -p "$(dirname "$out")"
  local prompt="AGENTS.md と codex/roles/${role}.md を読み、その役割を実行してください。
対象: $*
出力先: ${out}
書いてよいのは出力先（と役割ファイルが明示したファイル）だけです。git の commit / push はしないでください。終わったら出力先のパスだけを返してください。"
  local log=".codex-logs/$(date +%Y%m%d-%H%M%S)_${role}_$$_$RANDOM"
  local prev=""
  if [ -e "$out" ]; then prev="$out.prev.$$"; mv "$out" "$prev"; fi
  if codex exec -C "$ROOT" -s workspace-write --ephemeral \
       -c model_reasoning_effort="$(effort_of "$role")" \
       -o "$log.last" "$prompt" > "$log.log" 2>&1 && [ -s "$out" ]; then
    [ -n "$prev" ] && rm -f "$prev"
    echo "OK   $role -> $out"
  else
    rm -f "$out"; [ -n "$prev" ] && mv "$prev" "$out"
    echo "FAIL $role（ログ: $log.log）"; return 1
  fi
}

run_role() {  # role outdir "texts" "extras"
  local role="$1" outdir="$2" texts="$3" extras="$4" t
  case " $READERS " in
    *" $role "*)
      if [ "$role" = jd-screener ] && [ -f media/package.md ]; then t="media/package.md $texts"; else t="$texts"; fi ;;
    *) t="$texts $extras" ;;
  esac
  run_one "$role" "$outdir/$role.md" $t
}
export -f run_one run_role effort_of
export ROOT CODEX_DRY READERS

panel() {  # outdir "roles..." "texts" "extras"
  local outdir="$1" roles="$2" texts="$3" extras="${4:-}"
  if [ "${CODEX_DRY:-}" != 1 ] && [ -d "$outdir" ] && [ -n "$(find "$outdir" -maxdepth 1 -name '*.md' ! -name 'decision*.md' -print -quit)" ]; then
    local old="$outdir/_old/$(date +%Y%m%d-%H%M%S)"; mkdir -p "$old"
    find "$outdir" -maxdepth 1 -name '*.md' ! -name 'decision*.md' -exec mv {} "$old"/ \;
  fi
  [ "${CODEX_DRY:-}" = 1 ] || mkdir -p "$outdir"
  [ "${CODEX_DRY:-}" = 1 ] || [ -z "${PRE_CMD:-}" ] || eval "$PRE_CMD"
  printf '%s\n' $roles | xargs -P "$PAR" -I{} bash -c 'run_role "$1" "$2" "$3" "$4"' _ {} "$outdir" "$texts" "$extras"
  local rc=$? missing=""
  if [ "${CODEX_DRY:-}" != 1 ]; then
    for r in $roles; do [ -s "$outdir/$r.md" ] || missing="$missing $r"; done
    if [ "$rc" -ne 0 ] || [ -n "$missing" ]; then
      echo "中断: 失敗または欠測の役割があります（${missing:- 終了コード $rc}）。統合しません（判断は保留）。再実行してください。" >&2
      return 1
    fi
  fi
  run_one rv-chief "$outdir/summary.md" "$outdir/ 内の今回の全レビュー（${roles}）。_old/ は読まない。本文: ${texts}。資料: ${extras}。rule-proposals.md も $outdir/ に書く"
}

cmd="${1:-}"; shift || true
case "$cmd" in
  run)
    run_one "$@" ;;
  review)
    kind="${1:-}"; shift || true
    case "$kind" in
      episode)
        n="$1"; f="manuscript/draft/$n.md"; [ -f "$f" ] || { echo "初稿がありません: $f"; exit 1; }
        roles="rv-editor rv-ranker rv-continuity rv-style rv-regress"   # 既定は暫定（docs/cadence.md）
        [ "${2:-}" = "--full" ] && roles="rv-editor rv-ranker rv-character rv-newcomer rv-buyer rv-continuity rv-style rv-emotion rv-comic rv-regress"
        PRE_CMD="scripts/rules-check.sh --scope episode $f > review/$n/rules-check.md"
        panel "review/$n" "$roles" "$f" "plot/episodes/$n.md review/$n/rules-check.md" ;;
      plot)
        n="$1"; f="plot/episodes/$n.md"; [ -f "$f" ] || { echo "プロットがありません: $f"; exit 1; }
        panel "review/$n/plot" "rv-editor rv-ranker rv-continuity rv-comic" "$f" "plot/series.md" ;;
      arc)
        a="$1"; b="$2"
        texts=$(for i in $(seq -w "$a" "$b"); do echo "manuscript/final/$i.md"; done | tr '\n' ' ')
        extras=$(for i in $(seq -w "$a" "$b"); do echo "plot/episodes/$i.md"; done | tr '\n' ' ')
        aroles="rv-editor rv-ranker rv-character rv-newcomer rv-buyer rv-emotion rv-comic rv-continuity rv-style dv-story jd-editor jd-ranking rv-regress"   # 既定は暫定
        PRE_CMD="scripts/rules-check.sh --scope arc $texts > review/arc_${a}-${b}/rules-check.md"
        panel "review/arc_${a}-${b}" "$aroles" "$texts" "$extras plot/series.md review/arc_${a}-${b}/rules-check.md" ;;
      pitch)
        panel "review/pitch" "rv-editor rv-ranker rv-buyer rv-comic media-mix dv-premise jd-editor jd-ranking mk-platform" "concept/pitch.md" "plot/series.md concept/market.md concept/platform.md" ;;
      package)
        panel "review/package" "mk-package jd-screener rv-ranker rv-newcomer dv-premise" "media/package.md" "concept/market.md" ;;
      opening)
        a="$1"; b="$2"
        texts=$(for i in $(seq -w "$a" "$b"); do echo "manuscript/draft/$i.md"; done | tr '\n' ' ')
        extras=$(for i in $(seq -w "$a" "$b"); do echo "plot/episodes/$i.md"; done | tr '\n' ' ')
        PRE_CMD="scripts/rules-check.sh --scope arc $texts > review/opening_${a}-${b}/rules-check.md"
        panel "review/opening_${a}-${b}" "jd-screener jd-editor jd-ranking dv-story rv-ranker rv-character rv-newcomer rv-style rv-regress" "$texts" "media/package.md $extras plot/series.md rules/style.md review/opening_${a}-${b}/rules-check.md" ;;
      offer)
        panel "review/offer" "jd-editor jd-ranking jd-screener dv-premise media-mix mk-platform" "manuscript/final/" "media/package.md concept/pitch.md concept/platform.md media/production-log.md media/author-notes.md plot/series.md art/characters.md media/arcs/ media/submission/" ;;
      org)
        panel "review/org" "org-judge dv-org" "CLAUDE.md AGENTS.md docs/ codex/roles/ .claude/ scripts/codex.sh" "" ;;
      *) echo "review の種類: episode|plot|arc|pitch|package|opening|offer|org"; exit 1 ;;
    esac ;;
  consult)
    f="${1:?相談ファイルを指定（consult/…md）}"; [ -s "$f" ] || { echo "相談ファイルがありません: $f" >&2; exit 1; }
    run_one counsel "${f%.md}.counsel.md" "$f" ;;
  respond)
    d="${1:?レビューのフォルダを指定}"; r="$d/response"
    [ -s "$d/summary.md" ] || { echo "summary.md がありません: $d" >&2; exit 1; }
    if [ "${CODEX_DRY:-}" != 1 ] && [ -n "$(find "$r" -maxdepth 1 -name '*.md' -print -quit 2>/dev/null)" ]; then
      old="$r/_old/$(date +%Y%m%d-%H%M%S)"; mkdir -p "$old"; mv "$r"/*.md "$old"/
    fi
    run_one rc-cause   "$r/cause.md"  "$d/summary.md ledger/findings.tsv docs/stage.md" || exit 1
    run_one rc-remedy  "$r/remedy.md" "$r/cause.md $d/summary.md docs/review-response.md docs/stage.md" || exit 1
    run_one rc-critic  "$r/critic.md" "$r/remedy.md $r/cause.md docs/review-response.md" || exit 1
    run_one rc-decide  "$r/decision.draft.md" "$d/summary.md $r/cause.md $r/remedy.md $r/critic.md ledger/findings.tsv"  || exit 1
    echo "完了: $r/decision.draft.md を確認して $d/decision.md にする（編集長）。その後 scripts/ledger.py import $d/decision.md" ;;
  verify)
    d="${1:?レビューのフォルダを指定}"; shift
    run_one rc-verify "$d/response/verify.md" "$d/decision.md ledger/findings.tsv $*" || exit 1
    CODEX_VERIFY=1 python3 scripts/ledger.py apply-verify "$d/response/verify.md" ;;
  *) sed -n '2,28p' "$0"; exit 1 ;;
esac
