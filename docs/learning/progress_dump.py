#!/usr/bin/env python3
"""Print the review queue and effective levels from progress.xlsx as markdown.

Usage: python3 docs/learning/progress_dump.py [path/to/progress.xlsx]
Needs openpyxl. Computes effective levels itself (does not trust cached formula values).
Rule: effective level counts only when verdict is Verified; level 3 needs reviewer tier "strong", else capped at 2.
"""
import sys
from pathlib import Path
from openpyxl import load_workbook

path = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).with_name("progress.xlsx")
wb = load_workbook(path)  # raw cell values, formulas stay strings and are ignored


def v(row, i):
    x = row[i].value
    return "" if x is None else str(x).strip()


def skills(ws):
    out, queue = [], []
    for row in ws.iter_rows(min_row=2):
        sid = v(row, 0)
        if not sid:
            continue
        claim = int(v(row, 3) or 0); proof = v(row, 4); verdict = v(row, 6)
        ver = int(v(row, 7) or 0); tier = v(row, 8)
        eff = 0
        if verdict == "Verified":
            eff = 2 if (ver >= 3 and tier != "strong") else ver
        flag = ""
        if claim > 0 and not proof:
            flag = "NO PROOF (ignored)"
        elif verdict == "Rejected":
            flag = "REJECTED"
        elif verdict == "Verified" and ver >= 3 and tier != "strong":
            flag = "capped at 2 (needs strong-model review)"
        elif claim > 0 and verdict != "Verified":
            flag = "awaiting review"
        out.append((sid, v(row, 2), claim, verdict or "-", eff, flag))
        if flag in ("awaiting review", "REJECTED") or flag.startswith("capped"):
            queue.append(f"{sid}: claimed {claim}, {flag}; proof: {proof or '-'}")
        if flag.startswith("NO PROOF"):
            queue.append(f"{sid}: claimed {claim} but NO PROOF, ask for it")
    return out, queue


print("# Progress report (generated, paste the tables into HANDOFF.md)\n")
queue = []
for name in ("AI-200", "AZ-900", "Core skills"):
    rows, q = skills(wb[name]); queue += [f"[{name}] {x}" for x in q]
    print(f"## {name} (effective levels)\n| ID | Skill | Claimed | Verdict | Effective | Flag |\n|---|---|---|---|---|---|")
    for sid, sk, c, vd, e, fl in rows:
        print(f"| {sid} | {sk[:70]} | {c} | {vd} | {e} | {fl} |")
    print()

wl = wb["Labs"]
print("## Labs\n| Lab | Status | Verdict | Counts |\n|---|---|---|---|")
for row in wl.iter_rows(min_row=2):
    if not v(row, 0):
        continue
    st, vd, where, cl = v(row, 3), v(row, 7), v(row, 2), v(row, 5)
    counts = "Y" if (vd == "Verified" and st == "done" and (where != "real" or cl == "Y")) else "N"
    print(f"| {v(row, 0)} | {st} | {vd or '-'} | {counts} |")
    if st == "done" and not v(row, 4):
        queue.append(f"[Labs] {v(row, 0)} marked done with NO PROOF")
    elif st == "done" and vd != "Verified":
        queue.append(f"[Labs] {v(row, 0)} done, awaiting review")
    if st == "done" and where == "real" and cl != "Y":
        queue.append(f"[Labs] {v(row, 0)} real-Azure lab without cleanup: cost risk, check first")
print()

ws = wb["Sessions"]
unrev = [(v(r, 0)[:10], v(r, 2), v(r, 3), v(r, 5)) for r in ws.iter_rows(min_row=2) if v(r, 0) and v(r, 8) != "Reviewed"]
for d, m, les, cant in unrev:
    queue.append(f"[Session {d}] model={m or '?'} lesson={les or '?'} not reviewed; could not do: {cant or '-'}" + (" (WEAK MODEL: re-grill)" if m == "weak" else ""))

print("## Review queue (grill these first)")
print("\n".join(f"- {q}" for q in queue) if queue else "- nothing pending")
