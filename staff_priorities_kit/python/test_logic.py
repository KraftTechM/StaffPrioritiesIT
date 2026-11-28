"""Independent re-implementation of the overdue rules over the CSV. Run after generate_data.py
with the SAME as-of:  python test_logic.py "2026-11-28 06:00" """
import csv, sys
from datetime import datetime
from pathlib import Path

as_of = datetime.fromisoformat(sys.argv[1])
rows = list(csv.DictReader(open(Path(__file__).parents[1] / "data" / "staff_priority.csv", encoding="utf-8")))

def flags(r):
    def past(d, t):  # string comparison of ISO timestamps
        return bool(d) and f"{d} {t or '23:59:59'}" < f"{as_of:%Y-%m-%d %H:%M:%S}"
    n = r["NextUpdateUtc"]
    return (past(r["BestPossibleDate"], r["BestPossibleTime"]), past(r["ExpectedDate"], r["ExpectedTime"]),
            past(r["DeadlineDate"], r["DeadlineTime"]), bool(n) and n < f"{as_of:%Y-%m-%d %H:%M:%S}")

live = [r for r in rows if r["IsDeleted"] == "0"]
view = [r for r in live if r["StatusName"] in ("Active", "Review")]
shown = {r["PriorityName"][:6] for r in view if r["PriorityName"].startswith("EDGE") and any(flags(r))}
names = {r["PriorityID"] for r in view if any(flags(r))}
for n, expect in {1: False, 2: True, 3: False, 4: True, 5: False, 6: True, 7: False, 8: False}.items():
    assert (f"SP-{9000+n}" in names) is expect, f"EDGE {n} failed"
assert len({r["PriorityID"] for r in rows}) == len(rows), "duplicate IDs"
f = [flags(r) for r in view]
print("Edge cases 1-8: PASS")
print("Total", sum(map(any, f)), "| Best", sum(x[0] for x in f), "| Expected", sum(x[1] for x in f),
      "| Deadline", sum(x[2] for x in f), "| Next update", sum(x[3] for x in f))
