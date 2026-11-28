# Overdue Priorities Dashboard (Power BI)

A build kit for a report that answers: **what is overdue, who owns it, and which date was missed?**
It contains synthetic data, T-SQL, Power Query, DAX, a theme and a build guide. It does not contain a finished .pbix.

> Status: the data generator and Python rule checks were run. The T-SQL, Power Query, DAX and report layout
> have not been run on SQL Server or Power BI. Test them before relying on the results.

## When it is useful
Use it when each item has an owner, a status and one or more due dates.

| Field | Item | Owner / Coordinator | Possible dates |
|---|---|---|---|
| Operational risk | Remediation action | Action owner / Risk partner | Target, regulatory deadline, next review |
| Internal audit | Audit finding | Management owner / Auditor | Agreed date, extended date, follow-up |
| Clinical research | Study task | Investigator / Study coordinator | Planned, expected, submission deadline |
| IT service | Ticket or change | Assignee / Service manager | Response, resolution, next update |
| Insurance | Claim task | Handler / Supervisor | Target, legal deadline, next contact |
| CRM | Lead follow-up | Account owner / Team lead | Follow-up, proposal, close date |
| Projects | Milestone | Owner / PMO | Baseline, forecast, deadline |

## When it is not enough
- You need real-time data: Import mode shows data as of the last refresh.
- You need users to enter or edit data: use the source system or an application.
- You need history or trends (how overdue counts changed): add daily snapshots.
- You need business-day or holiday rules: add a calendar table and change the due-time logic.
- Users may see only their own items: add row-level security.

## Quick start
1. `python python/generate_data.py`
2. Run `sql/00_baseline.sql`, `sql/01_seed_data.sql`, `sql/02_gap_analysis.sql` (development server only).
3. Get `docs/CHANGE_PROPOSAL.md` approved, then run `sql/03_model_change_AFTER_APPROVAL.sql` and `sql/04_qa_tests.sql`.
4. Follow `docs/BUILD_GUIDE.md`.

## Rules to confirm for every new use
| Rule | Default |
|---|---|
| Overdue | due date/time strictly before now (UTC) |
| Missing time | due at 23:59:59 |
| Missing date | never overdue |
| Default statuses | Active, Review |
| Total Overdue | each item counted once |
| Deleted items | excluded |

## Customise

### A. Rename labels only (easiest)
Rename fields in the table visual, card labels, slicer headers and the page title. No code changes.
Example for audit: Priority Name -> Finding, Best Possible -> Agreed Date, Coordinator -> Auditor.

### B. Use your own data
Keep the output column names of `rpt.vw_StaffPriority` and map your columns to them. The DAX then needs no change.
Fragment of a view definition (replace the table and column names with yours):

```sql
SELECT FindingRef AS PriorityID,
       FindingTitle AS PriorityName,
       ActionOwnerId AS OwnerKey
       -- ...all other columns the view returns today
FROM audit.Finding;
```
Also repoint `vw_Owner`, `vw_Coordinator` and `vw_Status`. Without SQL Server, load Excel or CSV in Power Query
with the same names and types, and add the three `*DueUtc` columns there.

### C. Change statuses or colours
- Statuses: update rows in `rpt.DimStatus` directly (script 03 fills it only when it first creates the table),
  then change the slicer selection and the lists in `generate_data.py` and `test_logic.py`.
- RAG colours: edit the `RAG Colour` measure. Theme colours: `powerbi/theme.json`. Card fills: set on each card.

### D. Add a field (example: Department)
| Step | Where |
|---|---|
| 1. Propose name and type, get approval | `docs/CHANGE_PROPOSAL.md` |
| 2. Add to source (dev copy) | `en.StaffPriority` |
| 3. Add column to the model table, load procedure and view | `sql/03_...sql` |
| 4. Set the type | `powerbi/queries.pq` |
| 5. Add to table visual or slicer | Power BI |
| 6. Update checks | `sql/02`, `sql/04` (T1 column lists), `sql/05` rollback |
| 7. Add synthetic values | `python/generate_data.py` |

For a department slicer used across several tables, make it a dimension instead of a plain column.

### E. Add another due date (example: Review Date)
1. Add the date and time columns as in D.
2. Add `ReviewDueUtc` to the view.
3. Create the measure:

```DAX
Review Overdue =
VAR AsOf = [As Of UTC]
RETURN
    COUNTROWS (
        FILTER (
            FactStaffPriority,
            NOT ISBLANK ( FactStaffPriority[ReviewDueUtc] )
                && FactStaffPriority[ReviewDueUtc] < AsOf
        )
    ) + 0
```
4. **Add the same condition to `Total Overdue`**, otherwise the table will miss these items.
5. Add a card, and update `sql/04` and `python/test_logic.py`.

## Test after any change
- Card values equal the SQL results for the same as-of time.
- Table row count equals Total Overdue.
- Boundaries: due exactly now, one second ago, no time, no date.
- Slicer defaults survive save, publish and reset.

## Data protection
Use synthetic data for development. Do not put patient, customer or employee confidential data into
test files. Apply your organisation's access rules before publishing.
