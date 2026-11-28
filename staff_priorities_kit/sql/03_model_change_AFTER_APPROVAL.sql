/* Run ONLY after docs/CHANGE_PROPOSAL.md is approved. Additive and re-runnable. */
USE EagleNest;
GO
SET XACT_ABORT ON;
IF COL_LENGTH('rpt.FactStaffPriority','CoordinatorKey')   IS NULL ALTER TABLE rpt.FactStaffPriority ADD CoordinatorKey int NULL;
IF COL_LENGTH('rpt.FactStaffPriority','SequenceNo')       IS NULL ALTER TABLE rpt.FactStaffPriority ADD SequenceNo int NULL;
IF COL_LENGTH('rpt.FactStaffPriority','RAG')              IS NULL ALTER TABLE rpt.FactStaffPriority ADD RAG varchar(5) NULL;
IF COL_LENGTH('rpt.FactStaffPriority','BestPossibleDate') IS NULL ALTER TABLE rpt.FactStaffPriority ADD BestPossibleDate date NULL;
IF COL_LENGTH('rpt.FactStaffPriority','BestPossibleTime') IS NULL ALTER TABLE rpt.FactStaffPriority ADD BestPossibleTime time(0) NULL;
IF COL_LENGTH('rpt.FactStaffPriority','ExpectedDate')     IS NULL ALTER TABLE rpt.FactStaffPriority ADD ExpectedDate date NULL;
IF COL_LENGTH('rpt.FactStaffPriority','ExpectedTime')     IS NULL ALTER TABLE rpt.FactStaffPriority ADD ExpectedTime time(0) NULL;
IF COL_LENGTH('rpt.FactStaffPriority','DeadlineTime')     IS NULL ALTER TABLE rpt.FactStaffPriority ADD DeadlineTime time(0) NULL;
IF COL_LENGTH('rpt.FactStaffPriority','NextUpdateUtc')    IS NULL ALTER TABLE rpt.FactStaffPriority ADD NextUpdateUtc datetime2(0) NULL;
GO
IF OBJECT_ID('rpt.DimStatus') IS NULL
BEGIN
    CREATE TABLE rpt.DimStatus (StatusName varchar(20) NOT NULL PRIMARY KEY, SortOrder int NOT NULL);
    INSERT rpt.DimStatus VALUES ('Active',1),('Review',2),('On Hold',3),('Draft',4),('Completed',5),('Cancelled',6);
END;
GO
CREATE OR ALTER PROCEDURE rpt.usp_LoadStaffPriority AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRAN;
    DELETE FROM rpt.FactStaffPriority; DELETE FROM rpt.DimStaff;
    INSERT rpt.DimStaff SELECT StaffID, FullName FROM en.Staff;
    INSERT rpt.DimStaff VALUES (-1, N'Unassigned');
    INSERT rpt.FactStaffPriority (PriorityID,PriorityName,OwnerKey,CoordinatorKey,PriorityLevel,SequenceNo,
        StatusName,RAG,BestPossibleDate,BestPossibleTime,ExpectedDate,ExpectedTime,DeadlineDate,DeadlineTime,NextUpdateUtc)
    SELECT PriorityID,PriorityName,OwnerID,ISNULL(CoordinatorID,-1),PriorityLevel,SequenceNo,
        StatusName,RAG,BestPossibleDate,BestPossibleTime,ExpectedDate,ExpectedTime,DeadlineDate,DeadlineTime,NextUpdateUtc
    FROM en.StaffPriority WHERE IsDeleted = 0;
    COMMIT;
END;
GO
CREATE OR ALTER VIEW rpt.vw_StaffPriority AS
SELECT PriorityID, PriorityName, OwnerKey, CoordinatorKey, PriorityLevel, SequenceNo, StatusName, RAG,
       BestPossibleDate, BestPossibleTime, ExpectedDate, ExpectedTime, DeadlineDate, DeadlineTime, NextUpdateUtc,
       -- date + time (UTC). No time = end of day. No date = NULL.
       DATEADD(SECOND, DATEDIFF(SECOND, CAST('00:00' AS time), ISNULL(BestPossibleTime,'23:59:59')), CAST(BestPossibleDate AS datetime2(0))) AS BestPossibleDueUtc,
       DATEADD(SECOND, DATEDIFF(SECOND, CAST('00:00' AS time), ISNULL(ExpectedTime,'23:59:59')),     CAST(ExpectedDate     AS datetime2(0))) AS ExpectedDueUtc,
       DATEADD(SECOND, DATEDIFF(SECOND, CAST('00:00' AS time), ISNULL(DeadlineTime,'23:59:59')),     CAST(DeadlineDate     AS datetime2(0))) AS DeadlineDueUtc
FROM rpt.FactStaffPriority;
GO
CREATE OR ALTER VIEW rpt.vw_Owner AS
SELECT StaffKey AS OwnerKey, FullName AS OwnerName FROM rpt.DimStaff
WHERE StaffKey IN (SELECT OwnerKey FROM rpt.FactStaffPriority);
GO
CREATE OR ALTER VIEW rpt.vw_Coordinator AS
SELECT StaffKey AS CoordinatorKey, FullName AS CoordinatorName FROM rpt.DimStaff
WHERE StaffKey IN (SELECT CoordinatorKey FROM rpt.FactStaffPriority);
GO
CREATE OR ALTER VIEW rpt.vw_Status AS SELECT StatusName, SortOrder FROM rpt.DimStatus;
GO
EXEC rpt.usp_LoadStaffPriority;
GO
