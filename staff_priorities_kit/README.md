# Overdue Staff Priorities - Power BI build kit
Start with docs/BUILD_GUIDE.md. Approval gate: docs/CHANGE_PROPOSAL.md. Tests and competencies: docs/QA_AND_COMPETENCIES.md.
Folders: python/ (data + logic test), sql/ (run in numeric order; 05 is rollback only), powerbi/ (M, DAX, theme), data/ (CSV).

Verified: generator runs; Python edge cases 1-8 pass; seed rows load (258, unique IDs, SQLite smoke test).
NOT verified: T-SQL on SQL Server, Power Query, DAX and the report in Power BI. No .pbix is included.
Reference result for --as-of "2026-11-28 06:00", Status Active+Review:
Total 72, Best Possible 65, Expected 50, Deadline 40, Next Update 25.
