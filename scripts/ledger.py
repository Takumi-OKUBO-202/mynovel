#!/usr/bin/env python3
"""指摘の台帳。人や AI の記憶ではなく、機械が「未解決の指摘」を見張る。
  ledger.py add --source 本人|レビュー|組織|検査 --target <対象> --severity must|should|info --finding "…" [--cause 型]
  ledger.py import review/<対象>/decision.md      decision.md の FINDING: 行を台帳に登録
  ledger.py open [--target T]                      未解決（open / fixed=未検証）と保留を表示
  ledger.py accept <ID> "<完了条件>"                  完了条件を決める（open で未設定の時だけ。直した後は変えられない）
  ledger.py fixed <ID> <修正した場所> --by <直した人>   状態を fixed に（まだ完了ではない）
  ledger.py apply-verify <verify.md>               別の人（rc-verify）の検証結果を反映。pass のみ verified
  ledger.py check <対象>                            対象に未解決の must があれば終了コード1（関門で使う）
  ledger.py recur                                   同じ原因の型が2回以上で、規約（rules/checks.tsv か rules/style.md）に無いもの
  ledger.py brief                                   セッション開始時の表示
状態: open → fixed → verified。見送り=wontfix（理由必須）、保留=deferred（きっかけ必須）。
verified にできるのは apply-verify だけ。検証結果のファイルに `VERIFIER: <役>` があり、直した人（fixed_by）と別で、codex.sh verify 経由（CODEX_VERIFY=1）の時だけ受け付ける。
期限（due）: この話（既定）／章の中。「章の中」の指摘は、章のまとまりのレビュー（arc_*）で初めて検査する。毎話に持ち込まない。
"""
import sys, os, re, csv, argparse, datetime
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
F = os.environ.get("LEDGER_FILE") or os.path.join(ROOT, "ledger", "findings.tsv")
COLS = ["id","date","source","target","severity","finding","cause","status","due","accept","fixed_by","fix_ref","verify_ref","note"]

def load():
    if not os.path.exists(F): return []
    with open(F, newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f, delimiter="\t"))
def save(rows):
    os.makedirs(os.path.dirname(F), exist_ok=True)
    with open(F, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=COLS, delimiter="\t", extrasaction="ignore")
        w.writeheader(); [w.writerow({c: r.get(c, "") for c in COLS}) for r in rows]
def nid(rows):
    n = max([int(r["id"][2:]) for r in rows if re.match(r"F-\d+$", r["id"])] or [0]) + 1
    return f"F-{n:04d}"
def clean(s): return re.sub(r"[\t\r\n]+", " ", s or "").strip()
def add(rows, **k):
    r = {c: "" for c in COLS}
    r.update(id=nid(rows), date=datetime.date.today().isoformat(), status="open", severity="should", **{a: clean(b) for a, b in k.items()})
    rows.append(r); return r
def is_unresolved(r): return r["status"] in ("open", "fixed")
def show(rs):
    for r in rs:
        print(f'{r["id"]} [{r["severity"]}/{r["status"]}] ({r["source"]}・{r["target"]}) {r["finding"][:90]}' + (f' ←{r["cause"]}' if r["cause"] else ""))

def main():
    a = sys.argv[1:]
    if not a: print(__doc__); return 1
    cmd, rest = a[0], a[1:]; rows = load()
    if cmd == "add":
        p = argparse.ArgumentParser(); p.add_argument("--source", required=True); p.add_argument("--target", required=True)
        p.add_argument("--severity", default="should"); p.add_argument("--finding", required=True); p.add_argument("--cause", default="")
        o = p.parse_args(rest); r = add(rows, source=o.source, target=o.target, severity=o.severity, finding=o.finding, cause=o.cause) if False else None
        r = {c: "" for c in COLS}; r.update(id=nid(rows), date=datetime.date.today().isoformat(), status="open", source=clean(o.source), target=clean(o.target), severity=o.severity, finding=clean(o.finding), cause=clean(o.cause))
        rows.append(r); save(rows); print("追加", r["id"]); return 0
    if cmd == "import":
        path = rest[0]; target = os.path.basename(os.path.dirname(os.path.abspath(path))); n = 0
        for line in open(path, encoding="utf-8"):
            m = re.match(r"^FINDING:\s*(.+)$", line.strip())
            if not m: continue
            parts = [x.strip() for x in m.group(1).split("|")]
            if len(parts) < 4: print("形式エラー（severity|指摘|原因の型|直す/見送り:理由/保留:きっかけ）:", line.strip()); return 1
            sev, text, cause, act = parts[:4]; accept = parts[5] if len(parts) > 5 else ""; due = parts[4] if len(parts) > 4 and parts[4] else "この話"
            if due not in ("この話", "章の中"): print("期限は この話／章の中:", line.strip()); return 1
            if sev not in ("must", "should", "info"): print("severity は must/should/info:", line.strip()); return 1
            if any(x["target"] == target and x["finding"] == clean(text) for x in rows): continue
            r = {c: "" for c in COLS}; r.update(id=nid(rows), date=datetime.date.today().isoformat(), source="レビュー", target=target, severity=sev, finding=clean(text), cause=clean(cause), due=due, accept=clean(accept))
            if sev == "must" and act.startswith("直す") and not accept: print("must の「直す」には完了条件（6番目）が必要:", line.strip()); return 1
            if act.startswith("直す"): r["status"] = "open"
            elif act.startswith("見送り"):
                if ":" not in act and "：" not in act: print("見送りは理由が必要（見送り:理由）:", line.strip()); return 1
                r["status"] = "wontfix"; r["note"] = clean(act)
            elif act.startswith("保留"):
                if ":" not in act and "：" not in act: print("保留はきっかけが必要（保留:きっかけ）:", line.strip()); return 1
                r["status"] = "deferred"; r["note"] = clean(act)
            else: print("採否は 直す／見送り:理由／保留:きっかけ:", line.strip()); return 1
            rows.append(r); n += 1
        save(rows); print(f"登録 {n} 件"); return 0
    if cmd == "open":
        t = rest[rest.index("--target") + 1] if "--target" in rest else None
        rs = [r for r in rows if (t is None or r["target"] == t)]
        u = [r for r in rs if is_unresolved(r)]; d = [r for r in rs if r["status"] == "deferred"]
        print(f"未解決 {len(u)} 件（open/fixed=未検証）"); show(u)
        if d: print(f"保留 {len(d)} 件"); show(d)
        return 0
    if cmd == "accept":
        for r in rows:
            if r["id"] == rest[0]:
                if r["status"] != "open" or r.get("accept"): print("NG 完了条件を決められるのは、open で未設定の時だけです"); return 1
                r["accept"] = clean(rest[1]); save(rows); print("完了条件を設定", r["id"]); return 0
        print("ID なし"); return 1
    if cmd == "fixed":
        by = rest[rest.index("--by") + 1] if "--by" in rest else "unknown"
        for r in rows:
            if r["id"] == rest[0]: r["status"] = "fixed"; r["fix_ref"] = clean(rest[1]) if len(rest) > 1 and rest[1] != "--by" else ""; r["fixed_by"] = clean(by); save(rows); print("fixed（未検証）", r["id"], "by", by); return 0
        print("ID なし"); return 1
    if cmd == "apply-verify":
        n = ok = 0
        if os.environ.get("CODEX_VERIFY") != "1": print("NG apply-verify は scripts/codex.sh verify 経由でだけ実行できます"); return 1
        txt = open(rest[0], encoding="utf-8").read()
        mv = re.search(r"^VERIFIER:\s*(\S+)", txt, re.M)
        if not mv: print("NG 検証結果に『VERIFIER: <役>』がありません"); return 1
        verifier = mv.group(1)
        if verifier != "rc-verify": print(f"NG 検証者は rc-verify だけです（{verifier}）"); return 1
        target = os.path.basename(os.path.dirname(os.path.dirname(os.path.abspath(rest[0]))))
        for nl in txt.splitlines():
            mn = re.match(r"^NEW:\s*(must|should|info)\s*\|\s*(.+?)\s*\|\s*(.*)$", nl.strip())
            if mn:
                rr = {c: "" for c in COLS}; rr.update(id=nid(rows), date=datetime.date.today().isoformat(), source="検証", target=target, severity="should" if mn.group(1) == "must" else mn.group(1), finding=clean(mn.group(2)), cause=clean(mn.group(3)), status="open", due="章の中")
                rows.append(rr)
        for line in txt.splitlines():
            m = re.match(r"^VERIFY:\s*(F-\d+)\s*\|\s*(pass|fail)\s*\|\s*(.*)$", line.strip())
            if not m: continue
            for r in rows:
                if r["id"] == m.group(1) and r["status"] in ("fixed", "open"):
                    n += 1
                    if m.group(2) == "pass" and r["fixed_by"] and r["fixed_by"] == verifier:
                        print(f'NG {r["id"]}: 直した人と検証した人が同じです（{verifier}）'); continue
                    if m.group(2) == "pass" and r["status"] == "fixed": r["status"] = "verified"; r["verify_ref"] = rest[0]; ok += 1
                    elif m.group(2) == "fail": r["status"] = "open"; r["note"] = clean("検証で不合格: " + m.group(3))
        save(rows); print(f"検証 {n} 件（verified {ok} 件）"); return 0
    if cmd == "check":
        t = rest[0]; mr = re.match(r"^(?:arc|opening)_(\d+)-(\d+)$", t)
        def in_scope(r):
            if r["target"] == t: return r.get("due", "") in ("", "この話") or mr is not None
            if mr and re.match(r"^\d+$", r["target"]) and int(mr.group(1)) <= int(r["target"]) <= int(mr.group(2)): return r.get("due", "") in ("この話", "", "章の中")
            return False
        bad = [r for r in rows if in_scope(r) and r["severity"] == "must" and is_unresolved(r)]
        if bad: print(f"NG 未解決の must が {len(bad)} 件（{rest[0]}）"); show(bad); return 1
        print(f"OK 未解決の must なし（{rest[0]}）"); return 0
    if cmd == "recur":
        rules = ""
        for p in ("rules/checks.tsv", "rules/style.md"):
            fp = os.path.join(ROOT, p); rules += open(fp, encoding="utf-8").read() if os.path.exists(fp) else ""
        cnt = {}
        for r in rows:
            if r["cause"]: cnt.setdefault(r["cause"], []).append(r["id"])
        bad = {k: v for k, v in cnt.items() if len(v) >= 2 and k not in rules}
        for k, v in bad.items(): print(f"規約化が必要: 「{k}」 {len(v)}回（{', '.join(v)}）")
        if not bad: print("規約化が必要な型なし")
        return 0
    if cmd == "brief":
        u = [r for r in rows if is_unresolved(r)]; must = [r for r in u if r["severity"] == "must"]
        honnin = [r for r in u if r["source"] == "本人"]
        print(f"【指摘の台帳】未解決 {len(u)} 件（must {len(must)} 件、本人の指摘 {len(honnin)} 件）。作業の前に確認する（scripts/ledger.py open）。")
        show(honnin[:5] + [r for r in must if r not in honnin][:5]); return 0
    print(__doc__); return 1
sys.exit(main())
