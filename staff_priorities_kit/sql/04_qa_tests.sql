USE EagleNest;
/* For repeatable tests set @AsOf to the generator's --as-of AND set the same value in DAX [As Of UTC]. */
DECLARE @AsOf datetime2(0) = SYSUTCDATETIME();

-- T1 Reconciliation: both counts must be 0
SELECT 'Source not in model' AS Test, COUNT(*) AS Failures FROM (
  SELECT PriorityID,PriorityName,OwnerID,ISNULL(CoordinatorID,-1) c,PriorityLevel,SequenceNo,StatusName,RAG,BestPossibleDate,BestPossibleTime,ExpectedDate,ExpectedTime,DeadlineDate,DeadlineTime,NextUpdateUtc FROM en.StaffPriority WHERE IsDeleted=0
  EXCEPT
  SELECT PriorityID,PriorityName,OwnerKey,CoordinatorKey,PriorityLevel,SequenceNo,StatusName,RAG,BestPossibleDate,BestPossibleTime,ExpectedDate,ExpectedTime,DeadlineDate,DeadlineTime,NextUpdateUtc FROM rpt.FactStaffPriority) x
UNION ALL
SELECT 'Model not in source', COUNT(*) FROM (
  SELECT PriorityID,PriorityName,OwnerKey,CoordinatorKey,PriorityLevel,SequenceNo,StatusName,RAG,BestPossibleDate,BestPossibleTime,ExpectedDate,ExpectedTime,DeadlineDate,DeadlineTime,NextUpdateUtc FROM rpt.FactStaffPriority
  EXCEPT
  SELECT PriorityID,PriorityName,OwnerID,ISNULL(CoordinatorID,-1),PriorityLevel,SequenceNo,StatusName,RAG,BestPossibleDate,BestPossibleTime,ExpectedDate,ExpectedTime,DeadlineDate,DeadlineTime,NextUpdateUtc FROM en.StaffPriority WHERE IsDeleted=0) y;

-- T2 Cards with default slicers (must equal Power BI)
SELECT COALESCE(SUM(CASE WHEN BestPossibleDueUtc<@AsOf OR ExpectedDueUtc<@AsOf OR DeadlineDueUtc<@AsOf OR NextUpdateUtc<@AsOf THEN 1 ELSE 0 END),0) AS TotalOverdue,
       COALESCE(SUM(CASE WHEN BestPossibleDueUtc<@AsOf THEN 1 ELSE 0 END),0) AS BestPossibleOverdue,
       COALESCE(SUM(CASE WHEN ExpectedDueUtc<@AsOf THEN 1 ELSE 0 END),0) AS ExpectedOverdue,
       COALESCE(SUM(CASE WHEN DeadlineDueUtc<@AsOf THEN 1 ELSE 0 END),0) AS DeadlineOverdue,
       COALESCE(SUM(CASE WHEN NextUpdateUtc<@AsOf THEN 1 ELSE 0 END),0) AS NextUpdateOverdue
FROM rpt.vw_StaffPriority WHERE StatusName IN ('Active','Review');

-- T3 Per owner (test the Owner slicer)
SELECT o.OwnerName, COUNT(*) AS TotalOverdue
FROM rpt.vw_StaffPriority p JOIN rpt.vw_Owner o ON o.OwnerKey=p.OwnerKey
WHERE p.StatusName IN ('Active','Review')
  AND (BestPossibleDueUtc<@AsOf OR ExpectedDueUtc<@AsOf OR DeadlineDueUtc<@AsOf OR NextUpdateUtc<@AsOf)
GROUP BY o.OwnerName ORDER BY o.OwnerName;

-- T4 Data quality (report to the source owner; 0 expected)
SELECT 'Dates out of order' AS Check_, COUNT(*) AS Rows_ FROM rpt.vw_StaffPriority
WHERE BestPossibleDate > ExpectedDate OR ExpectedDate > DeadlineDate OR BestPossibleDate > DeadlineDate
UNION ALL SELECT 'Unknown status', COUNT(*) FROM rpt.FactStaffPriority f
WHERE NOT EXISTS (SELECT 1 FROM rpt.DimStatus s WHERE s.StatusName=f.StatusName)
UNION ALL SELECT 'Owner missing', COUNT(*) FROM rpt.FactStaffPriority f
WHERE NOT EXISTS (SELECT 1 FROM rpt.DimStaff s WHERE s.StaffKey=f.OwnerKey);
