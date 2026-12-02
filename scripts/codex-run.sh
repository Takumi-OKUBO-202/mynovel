#!/usr/bin/env bash
# Codex に依頼書を渡して実行する。
# 使い方: scripts/codex-run.sh <editor|ideas|artist> <codex/briefs/...md> [--background]
set -euo pipefail

ROLE="${1:?役割（editor|ideas|artist）を指定}"
BRIEF="${2:?依頼書のパスを指定}"
BG="${3:-}"

cd "$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
[ -f "$BRIEF" ] || { echo "依頼書がありません: $BRIEF" >&2; exit 1; }

COMP="$(ls -d "$HOME"/.claude/plugins/cache/openai-codex/codex/*/scripts/codex-companion.mjs 2>/dev/null | sort -V | tail -1)"
[ -n "$COMP" ] || { echo "Codex プラグインが見つかりません（/codex:setup を実行）" >&2; exit 1; }

case "$ROLE" in
  editor) EFFORT=medium ;;
  ideas)  EFFORT=medium ;;
  artist) EFFORT=low ;;
  *) echo "役割は editor / ideas / artist のどれか" >&2; exit 1 ;;
esac

PROMPT="AGENTS.md を読み、役割「${ROLE}」として依頼書 ${BRIEF} を実行してください。読むのは依頼書に書かれたファイルだけ、書いてよいのは依頼書の「出力先」だけです。git の commit / push はしないでください。終わったら出力先のパスだけを返してください。"

ARGS=(task --write --fresh --effort "$EFFORT")
[ "$BG" = "--background" ] && ARGS+=(--background)

exec node "$COMP" "${ARGS[@]}" "$PROMPT"
