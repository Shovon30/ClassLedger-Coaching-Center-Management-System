-- Run with writes paused before and after an upgrade. Save both sets of SSMS results privately.
IF DB_NAME() <> N'ClassLedgerDB'
    THROW 51400, 'Select ClassLedgerDB before recording counts.', 1;

SELECT @@SERVERNAME AS InstanceName, DB_NAME() AS DatabaseName,
       COL_LENGTH('dbo.Enrollments','EnrollmentEndDate') AS EndDateBytes;

SELECT 'Guardians' AS TableName, COUNT_BIG(*) AS Records FROM dbo.Guardians
UNION ALL SELECT 'Students', COUNT_BIG(*) FROM dbo.Students
UNION ALL SELECT 'Teachers', COUNT_BIG(*) FROM dbo.Teachers
UNION ALL SELECT 'Subjects', COUNT_BIG(*) FROM dbo.Subjects
UNION ALL SELECT 'Batches', COUNT_BIG(*) FROM dbo.Batches
UNION ALL SELECT 'Enrollments', COUNT_BIG(*) FROM dbo.Enrollments
UNION ALL SELECT 'ClassSessions', COUNT_BIG(*) FROM dbo.ClassSessions
UNION ALL SELECT 'Attendance', COUNT_BIG(*) FROM dbo.Attendance
UNION ALL SELECT 'FeeInvoices', COUNT_BIG(*) FROM dbo.FeeInvoices
UNION ALL SELECT 'Payments', COUNT_BIG(*) FROM dbo.Payments
UNION ALL SELECT 'Exams', COUNT_BIG(*) FROM dbo.Exams
UNION ALL SELECT 'Results', COUNT_BIG(*) FROM dbo.Results
ORDER BY TableName;

SELECT EnrollmentID, StudentID, BatchID, EnrollmentDate, AgreedMonthlyFee, EnrollmentStatus
FROM dbo.Enrollments ORDER BY EnrollmentID;
SELECT (SELECT SUM(AmountDue) FROM dbo.FeeInvoices) AS Billed,
       (SELECT SUM(AmountPaid) FROM dbo.Payments) AS Paid;
