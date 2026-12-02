#!/usr/bin/env bash
# 規約の機械検査。rules/checks.tsv の各行（id, 正規表現, メッセージ, 由来の指摘ID）を対象に当てる。
#   scripts/rules-check.sh <ファイル...>        結果を Markdown で標準出力（レビュー前に自動実行される）
# 規約を足す時は rules/checks.tsv に1行足す。**機械で拾えない規約は rules/style.md に「人の判断」と明記する。**
set -uo pipefail
cd "$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
echo "# 規約の機械検査（rules/checks.tsv）"
total=0
while IFS=$'\t' read -r id pat msg src; do
  [ "$id" = "id" ] || [ -z "$id" ] && continue
  for f in "$@"; do
    [ -f "$f" ] || continue
    out="$(grep -nP -- "$pat" "$f" 2>/dev/null | head -5)"
    if [ -n "$out" ]; then
      echo "- **$id** $msg（由来: $src）— $f"; echo "$out" | sed 's/^/    /'; total=$((total+1))
    fi
  done
done < rules/checks.tsv
n=$(($(wc -l < rules/checks.tsv)-1))
echo; echo "検査した規約: ${n} 件／違反のあった規約: ${total} 件"
