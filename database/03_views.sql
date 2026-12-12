USE ClassLedgerDB;
GO
CREATE OR ALTER VIEW dbo.vw_StudentEnrollmentDetails AS
SELECT e.EnrollmentID,s.StudentID,s.StudentName,b.BatchID,b.BatchName,
       u.SubjectName,t.TeacherName,e.EnrollmentDate,e.EnrollmentEndDate,e.EnrollmentStatus,e.AgreedMonthlyFee
FROM dbo.Enrollments e JOIN dbo.Students s ON s.StudentID=e.StudentID
JOIN dbo.Batches b ON b.BatchID=e.BatchID JOIN dbo.Subjects u ON u.SubjectID=b.SubjectID
JOIN dbo.Teachers t ON t.TeacherID=b.TeacherID;
GO
CREATE OR ALTER VIEW dbo.vw_AttendanceSummary AS
WITH eligible AS (
 SELECT e.EnrollmentID,c.SessionID,a.AttendanceStatus,
 MAX(CASE WHEN a.EnrollmentID IS NULL THEN 1 ELSE 0 END) OVER(PARTITION BY c.SessionID) AS Incomplete
 FROM dbo.ClassSessions c JOIN dbo.Enrollments e ON e.BatchID=c.BatchID
 AND c.SessionDate>=e.EnrollmentDate AND (e.EnrollmentEndDate IS NULL OR c.SessionDate<=e.EnrollmentEndDate)
 LEFT JOIN dbo.Attendance a ON a.SessionID=c.SessionID AND a.EnrollmentID=e.EnrollmentID
), counts AS (
 SELECT d.EnrollmentID,d.StudentName,d.BatchName,COUNT(m.SessionID) AS EligibleSessions,
 COUNT(CASE WHEN m.AttendanceStatus='Present' THEN 1 END) AS PresentCount,
 COUNT(CASE WHEN m.AttendanceStatus='Late' THEN 1 END) AS LateCount,
 COUNT(CASE WHEN m.AttendanceStatus='Absent' THEN 1 END) AS AbsentCount,
 COUNT(CASE WHEN m.AttendanceStatus='Excused' THEN 1 END) AS ExcusedCount,
 COUNT(m.SessionID)-COUNT(m.AttendanceStatus) AS MissingMarks,COALESCE(SUM(m.Incomplete),0) AS IncompleteRegisters
 FROM dbo.vw_StudentEnrollmentDetails d LEFT JOIN eligible m ON m.EnrollmentID=d.EnrollmentID
 GROUP BY d.EnrollmentID,d.StudentName,d.BatchName
)
SELECT *,CAST(100.0*(PresentCount+LateCount)/NULLIF(PresentCount+LateCount+AbsentCount,0) AS DECIMAL(5,2)) AS AttendancePercent
FROM counts;
GO
CREATE OR ALTER VIEW dbo.vw_InvoiceBalances AS
WITH totals AS (
 SELECT InvoiceID,COUNT(*) AS PaymentCount,SUM(AmountPaid) AS TotalPaid
 FROM dbo.Payments GROUP BY InvoiceID
), balances AS (
 SELECT i.InvoiceID,i.EnrollmentID,d.StudentName,d.BatchName,i.BillingMonth,i.DueDate,i.AmountDue,
 COALESCE(t.PaymentCount,0) AS PaymentCount,COALESCE(t.TotalPaid,0.00) AS TotalPaid,
 i.AmountDue-COALESCE(t.TotalPaid,0.00) AS Balance
 FROM dbo.FeeInvoices i JOIN dbo.vw_StudentEnrollmentDetails d ON d.EnrollmentID=i.EnrollmentID
 LEFT JOIN totals t ON t.InvoiceID=i.InvoiceID
)
SELECT *,CASE WHEN Balance=0 THEN 'Settled' WHEN PaymentCount=0 THEN 'Unpaid' ELSE 'Partially paid' END AS PaymentStatus,
 CAST(CASE WHEN Balance>0 AND DueDate<CAST(GETDATE() AS DATE) THEN 1 ELSE 0 END AS BIT) AS IsOverdue
FROM balances;
GO
CREATE OR ALTER VIEW dbo.vw_ExamResultDetails AS
SELECT x.ExamID,x.ExamName,x.ExamDate,d.BatchName,d.EnrollmentID,d.StudentName,x.TotalMarks,r.MarksObtained,
 CAST(100.0*r.MarksObtained/x.TotalMarks AS DECIMAL(5,2)) AS ScorePercent,
 CASE WHEN r.ExamID IS NULL THEN 'Pending' ELSE 'Recorded' END AS ResultStatus,r.Remarks
FROM dbo.Exams x JOIN dbo.vw_StudentEnrollmentDetails d ON d.BatchID=x.BatchID AND x.ExamDate>=d.EnrollmentDate
AND (d.EnrollmentEndDate IS NULL OR x.ExamDate<=d.EnrollmentEndDate)
LEFT JOIN dbo.Results r ON r.ExamID=x.ExamID AND r.EnrollmentID=d.EnrollmentID;
GO
