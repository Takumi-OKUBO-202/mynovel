#!/usr/bin/env bash
# Codex に役割を渡して実行する（codex exec を直接使う。並列実行できる）。
#
#   scripts/codex.sh run <役割> <出力先> <対象ファイル...>
#   scripts/codex.sh review episode <NNN>         初稿をレビュアー9人で読み、rv-chief が統合
#   scripts/codex.sh review plot <NNN>            書く前のプロットを4人で読み、統合
#   scripts/codex.sh review arc <NNN> <NNN>       確定稿の通し読み（5人）、統合
#   scripts/codex.sh review pitch                 G1 企画: 企画書と全体構成（9人。反対役・審査員を含む）、統合
#   scripts/codex.sh review package               G2 パッケージ: タイトル・あらすじ・タグ（5人）、統合
#   scripts/codex.sh review opening <NNN> <NNN>   G3 冒頭: 第1〜3話の確定前（6人。下読み・審査員・反対役）、統合
#   scripts/codex.sh review submit                G6 応募前: パッケージ・冒頭・企画（6人）、統合
#   scripts/codex.sh review org                   組織の採点（org-judge・dv-org）
#
# 役割の中身は codex/roles/<役割>.md。結果は出力先に書かれ、ログは .codex-logs/。
# 同時実行数は CODEX_PAR（既定 5）。CODEX_DRY=1 で実行せずに表示だけ。
set -uo pipefail

ROOT="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
cd "$ROOT"
mkdir -p .codex-logs
PAR="${CODEX_PAR:-5}"

effort_of() {
  case "$1" in
    rv-ranker|rv-character|rv-newcomer|rv-buyer|rv-comic|copywriter|archivist|fixer|artist|jd-screener) echo low ;;
    *) echo medium ;;
  esac
}

run_one() {  # role out targets...
  local role="$1" out="$2"; shift 2
  [ -f "codex/roles/$role.md" ] || { echo "役割がありません: $role" >&2; return 1; }
  mkdir -p "$(dirname "$out")"
  if [ "${CODEX_DRY:-}" = 1 ]; then echo "DRY  $role -> $out | 対象: $*"; return 0; fi
  local prompt="AGENTS.md と codex/roles/${role}.md を読み、その役割を実行してください。
対象: $*
出力先: ${out}
書いてよいのは出力先（と役割ファイルが明示したファイル）だけです。git の commit / push はしないでください。終わったら出力先のパスだけを返してください。"
  local log=".codex-logs/$(date +%Y%m%d-%H%M%S)_${role}_$$_$RANDOM"
  if codex exec -C "$ROOT" -s workspace-write --ephemeral \
       -c model_reasoning_effort="$(effort_of "$role")" \
       -o "$log.last" "$prompt" > "$log.log" 2>&1; then
    echo "OK   $role -> $out"
  else
    echo "FAIL $role（ログ: $log.log）"; return 1
  fi
}
export -f run_one effort_of
export ROOT

panel() {  # outdir "roles..." targets...
  local outdir="$1" roles="$2"; shift 2
  mkdir -p "$outdir"
  local targets="$*"
  printf '%s\n' $roles | xargs -P "$PAR" -I{} bash -c 'run_one "$1" "$2/$1.md" $3' _ {} "$outdir" "$targets"
  run_one rv-chief "$outdir/summary.md" "$outdir/ 内の全レビュー（${roles}）。本文: ${targets}。rule-proposals.md も $outdir/ に書く"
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
        panel "review/$n" "rv-editor rv-ranker rv-character rv-newcomer rv-buyer rv-continuity rv-style rv-emotion rv-comic" "$f" ;;
      plot)
        n="$1"; f="plot/episodes/$n.md"; [ -f "$f" ] || { echo "プロットがありません: $f"; exit 1; }
        panel "review/$n/plot" "rv-editor rv-ranker rv-continuity rv-comic" "$f" ;;
      arc)
        a="$1"; b="$2"; files=$(for i in $(seq -w "$a" "$b"); do echo "manuscript/final/$i.md"; done | tr '\n' ' ')
        panel "review/arc_${a}-${b}" "rv-editor rv-ranker rv-character rv-newcomer rv-buyer dv-story jd-editor jd-contest" "$files" ;;
      pitch)
        panel "review/pitch" "rv-editor rv-ranker rv-buyer rv-comic media-mix dv-premise dv-award jd-editor jd-contest" "concept/pitch.md plot/series.md concept/awards.md concept/market.md" ;;
      package)
        panel "review/package" "mk-package jd-screener rv-ranker rv-newcomer dv-premise" "media/package.md concept/market.md" ;;
      opening)
        a="$1"; b="$2"; files=$(for i in $(seq -w "$a" "$b"); do echo "manuscript/draft/$i.md"; done | tr '\n' ' ')
        panel "review/opening_${a}-${b}" "jd-screener jd-editor jd-contest dv-story rv-ranker rv-newcomer" "media/package.md $files" ;;
      submit)
        panel "review/submit" "jd-contest jd-editor jd-screener dv-award dv-premise mk-contest" "media/package.md concept/pitch.md concept/awards.md plot/series.md manuscript/final/" ;;
      org)
        panel "review/org" "org-judge dv-org" "CLAUDE.md AGENTS.md docs/ codex/roles/ .claude/ scripts/codex.sh" ;;
      *) echo "review の種類: episode|plot|arc|pitch"; exit 1 ;;
    esac ;;
  *) sed -n '2,12p' "$0"; exit 1 ;;
esac
