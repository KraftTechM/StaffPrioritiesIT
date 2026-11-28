/* READ ONLY. Which required fields are missing from the import model layer? Run before approval. */
USE EagleNest;
WITH Required(ReportField, SourceColumn, ModelColumn) AS (
    SELECT * FROM (VALUES
     ('ID','PriorityID','PriorityID'), ('Owner','OwnerID','OwnerKey'),
     ('Coordinator','CoordinatorID','CoordinatorKey'), ('Priority Name','PriorityName','PriorityName'),
     ('Priority','PriorityLevel','PriorityLevel'), ('Sequence','SequenceNo','SequenceNo'),
     ('Status','StatusName','StatusName'), ('RAG','RAG','RAG'),
     ('Best Possible','BestPossibleDate','BestPossibleDate'), ('Time 1','BestPossibleTime','BestPossibleTime'),
     ('Expected','ExpectedDate','ExpectedDate'), ('Time 2','ExpectedTime','ExpectedTime'),
     ('Deadline','DeadlineDate','DeadlineDate'), ('Time 3','DeadlineTime','DeadlineTime'),
     ('Next Update','NextUpdateUtc','NextUpdateUtc')) v(a,b,c)
)
SELECT r.ReportField, r.SourceColumn, s.DATA_TYPE AS SourceType, r.ModelColumn,
       CASE WHEN s.COLUMN_NAME IS NULL THEN 'MISSING IN SOURCE'
            WHEN m.COLUMN_NAME IS NULL THEN 'ADD TO MODEL' ELSE 'EXISTS' END AS Result
FROM Required r
LEFT JOIN INFORMATION_SCHEMA.COLUMNS s ON s.TABLE_SCHEMA='en'  AND s.TABLE_NAME='StaffPriority'     AND s.COLUMN_NAME=r.SourceColumn
LEFT JOIN INFORMATION_SCHEMA.COLUMNS m ON m.TABLE_SCHEMA='rpt' AND m.TABLE_NAME='FactStaffPriority' AND m.COLUMN_NAME=r.ModelColumn;
