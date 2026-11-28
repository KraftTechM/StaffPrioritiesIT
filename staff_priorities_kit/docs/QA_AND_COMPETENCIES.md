# QA test plan
Set the same fixed as-of time in the generator (--as-of), sql/04 (@AsOf) and the DAX [As Of UTC]. Restore UTCNOW() / SYSUTCDATETIME() afterwards.

| # | Test | Expected | Result |
|---|---|---|---|
| 1 | sql/02 after change | all 15 fields EXISTS | |
| 2 | sql/04 T1 | 0 and 0 failures | |
| 3 | Default view cards vs sql/04 T2 and python/test_logic.py | identical | |
| 4 | Table row count (export data) vs Total Overdue | identical | |
| 5 | Owner slicer, 3 owners vs sql/04 T3 | identical | |
| 6 | Coordinator = Unassigned | only rows with no coordinator; cards agree | |
| 7 | Coordinator + Owner with no matches | cards show 0, table empty | |
| 8 | Status = Completed | past completed items appear | |
| 9 | EDGE 1 (due exactly at as-of) and EDGE 3 (today, no time) | not listed | |
| 10 | EDGE 2, 4, 6 | listed | |
| 11 | EDGE 5 (all blank), EDGE 7 (default slicers), EDGE 8 (deleted) | not listed | |
| 12 | Reset to default / reopen | Owner All, Coordinator All, Status Active+Review | |
| 13 | Scheduled refresh in service | succeeds | |
| 14 | Visual comparison with mockup | layout, colours, column order match | |

Note: "now" moves at query time, data only at refresh. A priority updated in Eagle Nest after the last refresh can still show as overdue.

# Implementation log (fill in for QA: who, when, evidence)
1. Baseline model recorded  2. Gap analysis run  3. Proposal approved  4. T-SQL applied in DEV
5. Reload and reconciliation  6. Semantic model updated and published  7. Report built  8. Tests 1-14

# Competencies needed
| Area | Needed for this task | Level |
|---|---|---|
| T-SQL | ALTER TABLE, views, load procedures, reconciliation, rollback | Intermediate |
| Data modelling | star schema, grain, role of dimensions (Owner vs Coordinator) | Intermediate |
| Power Query | sources, parameters, data types | Basic-intermediate |
| DAX | filter context, iterators, blank handling, counting without double counting | Intermediate |
| Power BI report design | slicer defaults, conditional formatting, theme, layout fidelity | Intermediate |
| Power BI Service | publish, shared semantic model, gateway, refresh, permissions | Basic-intermediate |
| Date/time handling | UTC, missing times, boundary cases | Important |
| Requirements and change control | surface ambiguities, get approval, document | Intermediate |
| Testing | independent expected results, edge cases | Intermediate |
Python is only needed here for synthetic data and cross-checks.
