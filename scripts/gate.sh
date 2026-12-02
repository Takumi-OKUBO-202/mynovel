#!/usr/bin/env bash
# 関門の通過を機械で判定する。文書の約束ではなく、これが通らない限り次の工程に進まない。
#   scripts/gate.sh <レビューのフォルダ>      例: scripts/gate.sh review/opening_001-003
# 通過（終了コード0）の条件:
#   1. <フォルダ>/summary.md があり、1行目が GATE: GO か GATE: CONDITIONAL
#   2. summary.md が、同じフォルダの全レビュー（.md）より新しい（古い統合を使わない）
#   3. <フォルダ>/decision.md があり、`DECISION: 通過` を含み、summary.md より新しい
#   4. GATE: CONDITIONAL の時は、decision.md に `CONDITIONS_MET: yes` がある
#   5. 台帳（ledger/findings.tsv）に、この対象の未解決（open／fixed=未検証）の must が無い
#   6. SCORE があれば min>=3 かつ avg>=4.0（採点なしは SCORE: none）
# STOP を進める時は decision.md に `STOP_OVERRIDE: 本人承認 <日付>` を書く（編集長が単独で書いてはいけない）。
set -uo pipefail
d="${1:?レビューのフォルダを指定}"
fail(){ echo "NG  $d: $*"; exit 1; }
[ -s "$d/summary.md" ] || fail "summary.md がありません（review を実行）"
gate="$(sed -n 1p "$d/summary.md" | sed -n 's/^GATE: *//p')"
score="$(sed -n 2p "$d/summary.md" | sed -n 's/^SCORE: *//p')"
[ -n "$gate" ] || fail "summary.md の1行目が GATE: になっていません"
[ -n "$(sed -n 2p "$d/summary.md" | grep '^SCORE:')" ] || fail "summary.md の2行目が SCORE: になっていません（採点が無ければ SCORE: none）"
for f in "$d"/*.md; do
  case "$(basename "$f")" in summary.md|decision*.md|rule-proposals.md) continue;; esac
  [ "$f" -nt "$d/summary.md" ] && fail "$(basename "$f") が summary.md より新しい（統合し直す）"
done
[ -s "$d/decision.md" ] || fail "decision.md がありません（編集長の判断を書く）"
[ "$d/decision.md" -nt "$d/summary.md" ] || fail "decision.md が summary.md より古い（今回の統合に対する判断を書く）"
grep -q "^DECISION: *通過" "$d/decision.md" || fail "decision.md に『DECISION: 通過』がありません"
case "$gate" in
  GO) ;;
  CONDITIONAL) grep -q "^CONDITIONS_MET: *yes" "$d/decision.md" || fail "条件付き: decision.md に『CONDITIONS_MET: yes』がありません" ;;
  STOP) grep -qE "^STOP_OVERRIDE: *本人承認 *[0-9]{4}-[0-9]{2}-[0-9]{2}" "$d/decision.md" || fail "STOP です。日付つきの本人承認（STOP_OVERRIDE: 本人承認 YYYY-MM-DD）がありません" ;;
  NONE) fail "関門の審査員がいないレビューです（gate.sh は G1〜G3・G5 などの関門用）" ;;
  HOLD|*) fail "判定が $gate です（欠測・保留。再実行してください）" ;;
esac
if [ -n "$score" ] && [ "$score" != "none" ]; then
  avg="$(sed -n 's/.*avg=\([0-9.]*\).*/\1/p' <<<"$score")"; min="$(sed -n 's/.*min=\([0-9.]*\).*/\1/p' <<<"$score")"
  awk -v a="$avg" -v m="$min" 'BEGIN{exit !(a>=4.0 && m>=3)}' || fail "採点が通過基準（平均4.0以上・最低3以上）に届いていません: $score"
fi
python3 "$(dirname "$0")/ledger.py" check "$(basename "$d")" >/dev/null || fail "台帳に未解決（未検証を含む）の must があります: scripts/ledger.py open --target $(basename "$d")"
echo "OK  $d: GATE=$gate ${score:+SCORE=$score}"
