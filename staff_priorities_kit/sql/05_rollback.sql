/* Reverts 03. Then re-run the CREATE OR ALTER PROCEDURE block from 00_baseline.sql and EXEC it. */
USE EagleNest;
GO
DROP VIEW IF EXISTS rpt.vw_StaffPriority, rpt.vw_Owner, rpt.vw_Coordinator, rpt.vw_Status;
DROP TABLE IF EXISTS rpt.DimStatus;
DELETE FROM rpt.DimStaff WHERE StaffKey = -1;
ALTER TABLE rpt.FactStaffPriority DROP COLUMN IF EXISTS CoordinatorKey, SequenceNo, RAG, BestPossibleDate,
    BestPossibleTime, ExpectedDate, ExpectedTime, DeadlineTime, NextUpdateUtc;
GO
