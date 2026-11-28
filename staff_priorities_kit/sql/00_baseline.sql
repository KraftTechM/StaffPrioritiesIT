/* Simulates what ALREADY exists: Eagle Nest source (en) + current import model layer (rpt). DEV ONLY. */
IF DB_ID('EagleNest') IS NULL CREATE DATABASE EagleNest;
GO
USE EagleNest;
GO
IF SCHEMA_ID('en')  IS NULL EXEC('CREATE SCHEMA en');
IF SCHEMA_ID('rpt') IS NULL EXEC('CREATE SCHEMA rpt');
GO
CREATE TABLE en.Staff (StaffID int NOT NULL PRIMARY KEY, FullName nvarchar(100) NOT NULL);
CREATE TABLE en.StaffPriority (
    PriorityID       varchar(10)   NOT NULL PRIMARY KEY,
    PriorityName     nvarchar(200) NOT NULL,
    OwnerID          int           NOT NULL REFERENCES en.Staff(StaffID),
    CoordinatorID    int           NULL     REFERENCES en.Staff(StaffID),
    PriorityLevel    char(2)       NOT NULL,
    SequenceNo       int           NOT NULL,
    StatusName       varchar(20)   NOT NULL,
    RAG              varchar(5)    NULL CHECK (RAG IN ('Red','Amber','Green')),
    BestPossibleDate date NULL, BestPossibleTime time(0) NULL,
    ExpectedDate     date NULL, ExpectedTime     time(0) NULL,
    DeadlineDate     date NULL, DeadlineTime     time(0) NULL,
    NextUpdateUtc    datetime2(0)  NULL,
    IsDeleted        bit           NOT NULL DEFAULT 0
);
CREATE TABLE rpt.DimStaff (StaffKey int NOT NULL PRIMARY KEY, FullName nvarchar(100) NOT NULL);
CREATE TABLE rpt.FactStaffPriority (
    PriorityID    varchar(10)   NOT NULL PRIMARY KEY,
    PriorityName  nvarchar(200) NOT NULL,
    OwnerKey      int           NOT NULL,
    PriorityLevel char(2)       NOT NULL,
    StatusName    varchar(20)   NOT NULL,
    DeadlineDate  date          NULL
);
GO
CREATE OR ALTER PROCEDURE rpt.usp_LoadStaffPriority AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRAN;
    DELETE FROM rpt.FactStaffPriority; DELETE FROM rpt.DimStaff;
    INSERT rpt.DimStaff SELECT StaffID, FullName FROM en.Staff;
    INSERT rpt.FactStaffPriority (PriorityID,PriorityName,OwnerKey,PriorityLevel,StatusName,DeadlineDate)
    SELECT PriorityID,PriorityName,OwnerID,PriorityLevel,StatusName,DeadlineDate
    FROM en.StaffPriority WHERE IsDeleted = 0;
    COMMIT;
END;
GO
