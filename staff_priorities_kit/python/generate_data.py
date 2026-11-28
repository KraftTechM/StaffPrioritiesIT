"""Synthetic Eagle Nest 'Staff Priorities' data. Standard library only (Python 3.9+).

  python generate_data.py                              # dates relative to current UTC
  python generate_data.py --as-of "2026-11-28 06:00"   # reproducible

Outputs: ../data/staff.csv, ../data/staff_priority.csv, ../sql/01_seed_data.sql
"""
import argparse, csv, random
from datetime import datetime, timedelta, timezone, date, time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OWNERS = ["A. Miller","B. Smith","C. Brown","D. Wilson","E. Davis","F. Garcia","G. Lee",
          "H. Robinson","I. Martinez","J. Clark","K. Lewis","L. Walker","N. Young","O. Hall"]
COORDS = ["J. Carter","K. Nguyen","M. Patel","R. Ivanova","S. Okafor"]
VERBS = ["Improve","Review","Update","Complete","Implement","Migrate","Automate","Consolidate","Audit","Redesign"]
NOUNS = ["onboarding process","data quality rules","security policies","KRI thresholds","vendor register",
         "reporting dashboard","access controls","BCP test plan","training catalogue","archive routine",
         "incident workflow","reconciliation checks","risk taxonomy","service catalogue"]
COLUMNS = ["PriorityID","PriorityName","OwnerID","CoordinatorID","PriorityLevel","SequenceNo","StatusName",
           "RAG","BestPossibleDate","BestPossibleTime","ExpectedDate","ExpectedTime","DeadlineDate",
           "DeadlineTime","NextUpdateUtc","IsDeleted"]

# First 10 rows reproduce the mockup so the top of the table matches it.
MOCK = """1001|A. Miller|J. Carter|Improve onboarding|P1|10|Active|Red|01-10|01-20|02-05|09:00|12:00|16:00|01-28 14:00
1003|B. Smith|K. Nguyen|Data quality review|P2|20|Review|Amber|01-12|01-25|02-10|10:00|13:30|17:00|01-29 09:00
1007|C. Brown|J. Carter|Update security policies|P1|30|Active|Red|01-15|01-22|02-01|08:30|11:00|15:00|01-27 16:00
1010|D. Wilson|M. Patel|System performance tuning|P3|40|Active|Green|01-18|01-28|02-12|09:00|14:00|18:00|01-29 11:30
1012|E. Davis|K. Nguyen|Complete compliance actions|P2|50|Review|Amber|01-20|01-27|02-08|08:00|12:00|15:30|01-26 10:00
1015|F. Garcia|M. Patel|Staff training rollout|P2|60|Active|Red|01-22|01-29|02-15|09:30|13:00|16:30|01-28 15:00
1018|G. Lee|J. Carter|Vendor contract renewal|P1|70|Active|Red|01-05|01-17|01-31|08:30|11:30|14:00|01-24 09:00
1020|H. Robinson|K. Nguyen|Improve reporting dashboard|P3|80|Review|Green|01-16|01-26|02-05|10:00|14:30|17:30|01-28 12:00
1023|I. Martinez|M. Patel|Implement user feedback|P2|90|Active|Amber|01-19|01-24|02-07|09:00|12:30|16:00|01-27 13:00
1026|J. Clark|J. Carter|Archive legacy data|P3|100|Active|Green|01-14|01-23|02-03|08:00|11:00|15:00|01-29 10:00"""

def due(d, t):
    """Business rule: no date -> no due; no time -> end of that day (UTC)."""
    return None if d is None else datetime.combine(d, t or time(23, 59, 59))

def staff_rows():
    return [(i + 1, n) for i, n in enumerate(OWNERS + COORDS)]

def generate(as_of, n_random=240, seed=42):
    rnd = random.Random(seed)
    ids = {n: i for i, n in staff_rows()}
    rows = []
    def add(pid, name, owner, coord, level, seq, status, rag, bp, ex, dl, nxt, deleted=0):
        bp, ex, dl = (x or (None, None) for x in (bp, ex, dl))
        rows.append(dict(zip(COLUMNS, [f"SP-{pid}", name, owner, coord, level, seq, status, rag,
                                       bp[0], bp[1], ex[0], ex[1], dl[0], dl[1], nxt, deleted])))
    for line in MOCK.splitlines():
        p = line.split("|")
        d = lambda s: date.fromisoformat("2025-" + s)
        t = time.fromisoformat
        add(int(p[0]), p[3], ids[p[1]], ids[p[2]], p[4], int(p[5]), p[6], p[7],
            (d(p[8]), t(p[11])), (d(p[9]), t(p[12])), (d(p[10]), t(p[13])),
            datetime.fromisoformat("2025-" + p[14]))

    def stamp(dt):  # round to 30 minutes
        return dt.replace(minute=30 if dt.minute >= 30 else 0, second=0, microsecond=0)

    pid, seq = 1100, 110
    for _ in range(n_random):
        pid += rnd.randint(1, 3)
        status = rnd.choices(["Active","Review","On Hold","Completed","Draft","Cancelled"],
                             [38, 14, 10, 28, 6, 4])[0]
        # best <= expected <= deadline, spread around as_of
        bp = stamp(as_of + timedelta(days=rnd.randint(-45, 60), hours=rnd.randint(-6, 8)))
        ex = bp + timedelta(days=rnd.randint(3, 15))
        dl = ex + timedelta(days=rnd.randint(3, 20))
        nxt = stamp(as_of + timedelta(days=rnd.randint(-2, 14), hours=rnd.randint(-8, 8)))
        split = lambda x: (x.date(), x.time() if rnd.random() > 0.05 else None)
        add(pid, f"{rnd.choice(VERBS)} {rnd.choice(NOUNS)}", ids[rnd.choice(OWNERS)],
            ids[rnd.choice(COORDS)] if rnd.random() > 0.04 else None,
            rnd.choices(["P1","P2","P3"], [2, 5, 3])[0], seq, status,
            rnd.choices(["Red","Amber","Green"], [2, 3, 5])[0],
            split(bp), split(ex) if rnd.random() > 0.03 else None, split(dl),
            nxt if status not in ("Completed","Cancelled") and rnd.random() > 0.05 else None,
            1 if rnd.random() < 0.02 else 0)
        seq += 10

    # Deterministic edge cases for QA
    far = as_of + timedelta(days=30)
    F = (far.date(), time(12, 0))
    def edge(n, label, bp=F, ex=F, dl=F, nxt=far, status="Active", deleted=0):
        add(9000 + n, "EDGE " + label, 1, 15, "P3", 9000 + n, status, "Green", bp, ex, dl, nxt, deleted)
    exact = lambda x: (x.date(), x.time())
    edge(1, "due exactly now (not overdue)", bp=exact(as_of))
    edge(2, "due 1 sec ago (overdue)", bp=exact(as_of - timedelta(seconds=1)))
    edge(3, "today, no time (not overdue)", bp=(as_of.date(), None))
    edge(4, "yesterday, no time (overdue)", bp=((as_of - timedelta(days=1)).date(), None))
    edge(5, "all dates blank", bp=None, ex=None, dl=None, nxt=None)
    edge(6, "only next update overdue", nxt=as_of - timedelta(hours=1), status="Review")
    edge(7, "completed but past", bp=exact(as_of - timedelta(days=9)), status="Completed")
    edge(8, "deleted and past", bp=exact(as_of - timedelta(days=9)), deleted=1)
    return rows

def sql_value(v):
    if v is None: return "NULL"
    if isinstance(v, int): return str(v)
    if isinstance(v, datetime): return f"'{v:%Y-%m-%dT%H:%M:%S}'"
    return "N'" + str(v).replace("'", "''") + "'"

def write_outputs(rows):
    (ROOT / "data").mkdir(exist_ok=True)
    with open(ROOT / "data" / "staff.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f); w.writerow(["StaffID","FullName"]); w.writerows(staff_rows())
    with open(ROOT / "data" / "staff_priority.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, COLUMNS); w.writeheader()
        w.writerows([{k: ("" if v is None else v) for k, v in r.items()} for r in rows])
    sql = ["USE EagleNest;", "GO", "SET NOCOUNT ON; SET XACT_ABORT ON;", "BEGIN TRAN;",
           "DELETE FROM en.StaffPriority; DELETE FROM en.Staff;"]
    def inserts(table, cols, data):
        for i in range(0, len(data), 500):
            vals = ",\n".join("(" + ",".join(map(sql_value, r)) + ")" for r in data[i:i + 500])
            sql.append(f"INSERT INTO {table} ({','.join(cols)}) VALUES\n{vals};")
    inserts("en.Staff", ["StaffID","FullName"], staff_rows())
    inserts("en.StaffPriority", COLUMNS, [[r[c] for c in COLUMNS] for r in rows])
    sql += ["COMMIT;", "GO", "EXEC rpt.usp_LoadStaffPriority;", "GO", ""]
    (ROOT / "sql" / "01_seed_data.sql").write_text("\n".join(sql), encoding="utf-8")

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--as-of", help="UTC, e.g. '2026-11-28 06:00'")
    a = ap.parse_args()
    as_of = (datetime.fromisoformat(a.as_of) if a.as_of
             else datetime.now(timezone.utc).replace(tzinfo=None, microsecond=0))
    rows = generate(as_of)
    write_outputs(rows)
    print(f"{len(rows)} priorities written, as-of {as_of} UTC")
