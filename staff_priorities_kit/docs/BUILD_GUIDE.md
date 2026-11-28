# Build guide

## A. Database (SQL Server / Developer or Express, DEV only)
1. `python python/generate_data.py` (use `--as-of "YYYY-MM-DD HH:MM"` for repeatable tests)
2. Run sql/00_baseline.sql, then sql/01_seed_data.sql
3. Run sql/02_gap_analysis.sql and save the output (evidence for approval)
4. Get docs/CHANGE_PROPOSAL.md approved
5. Run sql/03_model_change_AFTER_APPROVAL.sql, then 02 again (all rows EXISTS), then 04

## B. Semantic model (StaffPriorities_Model.pbix)
1. Options > Current file > Data load: turn OFF Auto date/time
2. Create parameters and queries from powerbi/queries.pq; mode Import
3. Relationships, all one-to-many, single direction, active:
   - DimOwner[OwnerKey] -> FactStaffPriority[OwnerKey]
   - DimCoordinator[CoordinatorKey] -> FactStaffPriority[CoordinatorKey]
   - DimStatus[StatusName] -> FactStaffPriority[StatusName]

           DimOwner      DimCoordinator      DimStatus
               1\               |1               /1
                  *-------- FactStaffPriority --------*

4. DimStatus[StatusName]: Sort by column SortOrder
5. Add measures from powerbi/measures.dax
6. Formats: dates yyyy-MM-dd; times HH:mm; NextUpdateUtc yyyy-MM-dd HH:mm. SequenceNo: Summarization = Don't summarize
7. Hide keys, SortOrder, FactStaffPriority[StatusName] and the three *DueUtc columns
8. Publish to a workspace; set credentials, gateway (if on-premises) and scheduled refresh

## C. Report (separate file that references the model)
New file > Get data > Power BI semantic models > StaffPriorities_Model (live connection).
This keeps one governed import model. Needs a Power BI service account with permission to publish and build.
Without the service, put the report page in the model file and record that as a deviation.

View > Themes > Browse > powerbi/theme.json
Page: Format > Canvas settings > Custom, width 1664, height 860.

| Element | x, y, w, h | Settings |
|---|---|---|
| Header rectangle | 0, 0, 1664, 74 | fill #1B2A47 |
| Logo (your own image) | 40, 10, 50, 54 | |
| Title text | 115, 15, 750, 48 | "Staff Priorities  \|  Overdue Staff Priorities", white, 24 pt |
| Source text | 1180, 8, 465, 56 | "Source: Eagle Nest System – Staff Priorities / Mode: Import / All times UTC", white, 11 pt, right |
| Slicer Owner | 12, 88, 528, 102 | DimOwner[OwnerName], header "Priority Owner" |
| Slicer Coordinator | 560, 88, 525, 102 | DimCoordinator[CoordinatorName], header "Coordinator" |
| Slicer Status | 1105, 88, 527, 102 | DimStatus[StatusName], header "Status" |
| KPI container | 10, 206, 1625, 175 | white, border #D5D9E2, radius 12; send to back |
| Total Overdue card | 24, 224, 282, 140 | fill #1B2A47, white text |
| Divider line | 325, 240, 2, 106 | #D5D9E2 |
| Best Possible card | 347, 230, 310, 132 | fill #FFD9D9, icon colour #8B1A1A |
| Expected card | 678, 230, 300, 132 | fill #FFF0C7, icon #8A6100 |
| Deadline card | 998, 230, 300, 132 | fill #E3D6FA, icon #4B1D91 |
| Next Update card | 1318, 230, 308, 132 | fill #D3E3FD, icon #17509C |
| Table | 14, 400, 1621, 430 | below |

Slicers: style Dropdown, fill #F0F2F8, radius 8. Owner and Coordinator: no selection (shows All).
Status: multi-select with CTRL not required (turn "Multi-select with CTRL" off); tick Active and Review; "Select all" off. Save with this selection, then publish.
The saved selection is the default (and what "Reset to default" returns to).
Cards: category label on top, display units None. Add calendar icons with Insert > Image over each coloured card.

Table columns in order (rename for this visual):
PriorityID=ID, DimOwner[OwnerName]=Owner, DimCoordinator[CoordinatorName]=Coordinator, PriorityName=Priority Name,
PriorityLevel=Priority, SequenceNo=Sequence, DimStatus[StatusName]=Status,
[RAG Dot]=RAG, BestPossibleDate=Best Possible, ExpectedDate=Expected, DeadlineDate=Deadline,
BestPossibleTime=Time 1, ExpectedTime=Time 2, DeadlineTime=Time 3, NextUpdateUtc=Next Update Date/Time
- Date fields: use the column itself, not Date Hierarchy
- Filters on this visual: [Is Overdue Row] is 1
- RAG Dot > Conditional formatting > Font colour > Field value > [RAG Colour]
- Header fill #1B2A47, white bold; centre values except Priority Name; horizontal gridlines #E3E6EC; no banding
- Totals OFF; sort by Sequence ascending

## D. Matching the mockup
The mockup numbers (87 / 28 / 34 / 41 / 19) are illustrative; synthetic data gives different counts.
They also cannot arise if Best <= Expected <= Deadline (as in the mockup rows): Best Possible Overdue would then be
the largest of the three and Deadline the smallest. Tell the requester, so it is not raised as a bug.
The first 10 synthetic rows copy the mockup rows.
