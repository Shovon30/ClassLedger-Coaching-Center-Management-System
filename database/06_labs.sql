-- Run in SSMS in a new window. Each numbered section is independent.
USE ClassLedgerDB;
GO
-- 01 Environment. Also capture Help > About for the SSMS client version.
SELECT SERVERPROPERTY('ProductVersion') AS EngineVersion,SERVERPROPERTY('Edition') AS Edition,DB_NAME() AS CurrentDatabase;
GO
-- 02 DDL. Local temporary table, visible only in this session.
CREATE TABLE #Lab2 (ID INT PRIMARY KEY);
ALTER TABLE #Lab2 ADD Capacity SMALLINT CHECK(Capacity>0);
SELECT name FROM tempdb.sys.columns WHERE object_id=OBJECT_ID('tempdb..#Lab2');
DROP TABLE #Lab2;
GO
-- 03 DML. Inspect the reached values after each operation.
CREATE TABLE #Lab3(ID INT PRIMARY KEY,Amount DECIMAL(10,2));
INSERT #Lab3 OUTPUT inserted.* VALUES(1,300),(2,200);
UPDATE #Lab3 SET Amount=350 OUTPUT deleted.Amount AS BeforeAmount,inserted.Amount AS AfterAmount WHERE ID=1;
DELETE #Lab3 OUTPUT deleted.* WHERE ID=1;
SELECT * FROM #Lab3;
DROP TABLE #Lab3;
GO
-- 04 DQL. September invoices grouped by batch, with deterministic ordering.
SELECT BatchName,COUNT(*) AS Invoices,SUM(AmountDue) AS Billed FROM dbo.vw_InvoiceBalances
WHERE BillingMonth='20260901' GROUP BY BatchName HAVING COUNT(*)>=2 ORDER BY Billed DESC,BatchName;
GO
-- 05 DCL. Execute with a database administrator in a fresh session.
IF @@TRANCOUNT<>0 THROW 51200,'Start a new query window.',1;
BEGIN TRY
 BEGIN TRANSACTION;
 CREATE USER ClassLedgerLabReader WITHOUT LOGIN;
 CREATE TABLE dbo.ClassLedgerLabPermission (ID INT);
 GRANT VIEW DEFINITION ON dbo.ClassLedgerLabPermission TO ClassLedgerLabReader;
 GRANT SELECT ON dbo.ClassLedgerLabPermission TO ClassLedgerLabReader;
 EXECUTE AS USER='ClassLedgerLabReader';
 SELECT 'GRANT' AS Stage,HAS_PERMS_BY_NAME('dbo.ClassLedgerLabPermission','OBJECT','SELECT') AS CanRead;
 REVERT;
 DENY SELECT ON dbo.ClassLedgerLabPermission TO ClassLedgerLabReader;
 EXECUTE AS USER='ClassLedgerLabReader';
 SELECT 'DENY' AS Stage,HAS_PERMS_BY_NAME('dbo.ClassLedgerLabPermission','OBJECT','SELECT') AS CanRead;
 REVERT;
 REVOKE SELECT ON dbo.ClassLedgerLabPermission FROM ClassLedgerLabReader;
 SELECT COUNT(*) AS DirectSelectEntries FROM sys.database_permissions WHERE grantee_principal_id=USER_ID('ClassLedgerLabReader')
 AND major_id=OBJECT_ID('dbo.ClassLedgerLabPermission') AND permission_name='SELECT';
 ROLLBACK;
END TRY BEGIN CATCH
 IF USER_NAME()='ClassLedgerLabReader' REVERT;
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 05 TCL. Only the first amount should remain.
CREATE TABLE #Lab5(Amount DECIMAL(10,2));
BEGIN TRANSACTION;
INSERT #Lab5 VALUES(300);
COMMIT;
BEGIN TRANSACTION;
INSERT #Lab5 VALUES(250);
SELECT SUM(Amount) AS BeforeRollback FROM #Lab5;
ROLLBACK;
SELECT SUM(Amount) AS AfterRollback FROM #Lab5;
DROP TABLE #Lab5;
GO
-- 06 Built-in functions. The original five installments total 2500.
SELECT COUNT(*) AS Payments,SUM(AmountPaid) AS Paid,AVG(AmountPaid) AS AveragePayment,
 MIN(AmountPaid) AS Smallest,MAX(AmountPaid) AS Largest FROM dbo.Payments;
SELECT StudentName,DATEDIFF(DAY,EnrollmentDate,EnrollmentEndDate)+1 AS EligibleDays
FROM dbo.vw_StudentEnrollmentDetails WHERE EnrollmentEndDate IS NOT NULL;
SELECT CONVERT(char(10),GETDATE(),23) AS ReportDate,CAST(COALESCE(SUM(AmountPaid),0) AS DECIMAL(10,2)) AS TotalPaid FROM dbo.Payments;
GO
-- 07 Set operators. Use identifiers so namesakes remain separate.
SELECT StudentID INTO #Math FROM dbo.vw_StudentEnrollmentDetails WHERE BatchName='Math A' AND EnrollmentStatus='Active';
SELECT StudentID INTO #Physics FROM dbo.vw_StudentEnrollmentDetails WHERE BatchName='Physics A' AND EnrollmentStatus='Active';
SELECT StudentID FROM #Math UNION SELECT StudentID FROM #Physics;
SELECT StudentID FROM #Math INTERSECT SELECT StudentID FROM #Physics;
SELECT StudentID FROM #Math EXCEPT SELECT StudentID FROM #Physics;
DROP TABLE #Math,#Physics;
GO
-- 08 Inner join for teacher assignments; left join retains unpaid invoices.
SELECT b.BatchName,t.TeacherName FROM dbo.Batches b INNER JOIN dbo.Teachers t ON t.TeacherID=b.TeacherID;
SELECT i.InvoiceID,i.AmountDue,p.PaymentID,p.AmountPaid FROM dbo.FeeInvoices i LEFT JOIN dbo.Payments p ON p.InvoiceID=i.InvoiceID;
GO
-- 09 Nested queries. Compare scores within the same assessment.
SELECT r.StudentName,r.ExamName,r.MarksObtained FROM dbo.vw_ExamResultDetails r
WHERE r.MarksObtained>(SELECT AVG(m.MarksObtained) FROM dbo.Results m WHERE m.ExamID=r.ExamID);
GO
-- 10 Views. Distinguish missing marks from zeros; confirm issued bills are counted once.
SELECT * FROM dbo.vw_StudentEnrollmentDetails;
SELECT * FROM dbo.vw_AttendanceSummary;
SELECT * FROM dbo.vw_ExamResultDetails;
SELECT COUNT(*) AS Invoices,SUM(AmountDue) AS Billed,SUM(TotalPaid) AS Paid,SUM(Balance) AS Balance FROM dbo.vw_InvoiceBalances;
GO
-- 11 Triggers. Attempt an invalid multi-row score update, roll back even on unexpected acceptance.
IF @@TRANCOUNT<>0 THROW 51200,'Start a new query window.',1;
BEGIN TRY
 BEGIN TRANSACTION;
 UPDATE r SET MarksObtained=CASE WHEN r.MarksObtained=0 THEN 51 ELSE r.MarksObtained END
 FROM dbo.Results r JOIN dbo.Exams x ON x.ExamID=r.ExamID WHERE x.ExamName='Algebra quiz' AND x.TotalMarks=50;
 ROLLBACK;
 THROW 51201,'Expected seed Algebra quiz and error 51103.',1;
END TRY BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>51103 THROW;
 SELECT ERROR_NUMBER() AS ExpectedError,ERROR_MESSAGE() AS Message;
END CATCH;
GO
-- 12 Control structures. Use a fixed two-month loop for a reproducible lab.
IF EXISTS(SELECT 1 FROM dbo.vw_InvoiceBalances WHERE Balance>0) PRINT 'Outstanding invoices exist';
SELECT InvoiceID,CASE WHEN Balance=0 THEN 'Settled' WHEN TotalPaid=0 THEN 'Unpaid' ELSE 'Partially paid' END AS PaymentStatus FROM dbo.vw_InvoiceBalances;
DECLARE @month DATE='20260901';
WHILE @month<'20261101'
BEGIN
 SELECT @month AS BillingMonth,SUM(Balance) AS Balance FROM dbo.vw_InvoiceBalances WHERE BillingMonth=@month;
 SET @month=DATEADD(MONTH,1,@month);
END;
GO
