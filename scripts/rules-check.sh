#!/usr/bin/env bash
# 規約の機械検査。rules/checks.tsv の各行（id, 正規表現, メッセージ, 由来の指摘ID）を対象に当てる。
#   scripts/rules-check.sh <ファイル...>        結果を Markdown で標準出力（レビュー前に自動実行される）
#   scripts/rules-check.sh --scope world <ファイル...>   世界観（world/）の規約だけを当てる
# 規約を足す時は rules/checks.tsv に1行足す（scope 列: episode=毎話 / arc=章ごと / world=世界観。毎話にしてよいのは、機械で安く確実に拾えるものだけ）。**機械で拾えない規約は rules/style.md に「人の判断」と明記する。**
set -uo pipefail
export LC_ALL=C.UTF-8   # 日本語の文字クラスを1文字として数えるため
scope=episode; if [ "${1:-}" = "--scope" ]; then scope="$2"; shift 2; fi   # episode=毎話の規約だけ / arc=章ごとの規約も含める
cd "$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
echo "# 規約の機械検査（rules/checks.tsv）"
total=0
while IFS=$'\t' read -r id pat msg src sc; do
  [ "$id" = "id" ] || [ -z "$id" ] && continue
  case "$scope" in   # world=世界観（world/）の規約だけ。episode・arc では world の規約を当てない
    episode) [ "${sc:-episode}" != "episode" ] && continue ;;
    arc)     [ "${sc:-episode}" = "world" ] && continue ;;
    world)   [ "${sc:-episode}" != "world" ] && continue ;;
  esac
  for f in "$@"; do
    [ -f "$f" ] || continue
    out="$(grep -nP -- "$pat" "$f" 2>/dev/null | head -5)"
    if [ -n "$out" ]; then
      echo "- **$id** $msg（由来: $src）— $f"; echo "$out" | sed 's/^/    /'; total=$((total+1))
    fi
  done
done < "${RULES_FILE:-rules/checks.tsv}"
n=$(($(wc -l < "${RULES_FILE:-rules/checks.tsv}")-1))
echo; echo "検査した規約: ${n} 件／違反のあった規約: ${total} 件"
