# Data model change proposal (needs approval before sql/03 is run)

**Current import model:** rpt.DimStaff, rpt.FactStaffPriority (PriorityID, PriorityName, OwnerKey, PriorityLevel, StatusName, DeadlineDate).
This is a simulated baseline. In the real task, run sql/02_gap_analysis.sql and update this table from its result.

## New columns on rpt.FactStaffPriority (all nullable, additive)
| Column | Type | Source (en.StaffPriority) | Report field |
|---|---|---|---|
| CoordinatorKey | int | CoordinatorID (NULL -> -1 "Unassigned") | Coordinator |
| SequenceNo | int | SequenceNo | Sequence |
| RAG | varchar(5) | RAG | RAG |
| BestPossibleDate | date | BestPossibleDate | Best Possible |
| BestPossibleTime | time(0) | BestPossibleTime | Time 1 |
| ExpectedDate | date | ExpectedDate | Expected |
| ExpectedTime | time(0) | ExpectedTime | Time 2 |
| DeadlineTime | time(0) | DeadlineTime | Time 3 |
| NextUpdateUtc | datetime2(0) | NextUpdateUtc | Next Update |

## New objects
- rpt.DimStatus (StatusName varchar(20) PK, SortOrder int)
- Views rpt.vw_StaffPriority (adds three *DueUtc columns), vw_Owner, vw_Coordinator, vw_Status
- rpt.usp_LoadStaffPriority altered to load the new columns and the "Unassigned" row

## Impact
Source tables unchanged. Existing columns unchanged. Check other consumers of rpt.DimStaff for the new -1 row.
Rollback: sql/05_rollback.sql.

## Assumptions to confirm
1. Time 1/2/3 are the times of Best Possible / Expected / Deadline.
2. All stored dates and times are UTC. If they are local, convert in the load procedure.
3. A date with no time is due at 23:59:59 UTC.
4. Overdue means strictly earlier than now.
5. "Active priorities" means the Status slicer default (Active, Review); users may select other statuses.
6. Soft-deleted priorities are excluded.
7. Total Overdue counts each priority once.

Approved by: ______________   Date: ______
