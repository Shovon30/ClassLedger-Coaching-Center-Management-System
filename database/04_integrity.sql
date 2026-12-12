USE ClassLedgerDB;
GO
CREATE OR ALTER TRIGGER dbo.trg_Attendance_ValidateBatch ON dbo.Attendance AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.ClassSessions c WITH(HOLDLOCK) ON c.SessionID=i.SessionID
 JOIN dbo.Enrollments e WITH(HOLDLOCK) ON e.EnrollmentID=i.EnrollmentID
 WHERE c.BatchID<>e.BatchID OR c.SessionDate<e.EnrollmentDate OR c.SessionDate>e.EnrollmentEndDate)
 THROW 51101,'Attendance requires an eligible enrollment in this batch.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.trg_Results_ValidateBatchAndMarks ON dbo.Results AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.Exams x WITH(HOLDLOCK) ON x.ExamID=i.ExamID
 JOIN dbo.Enrollments e WITH(HOLDLOCK) ON e.EnrollmentID=i.EnrollmentID
 WHERE x.BatchID<>e.BatchID OR x.ExamDate<e.EnrollmentDate OR x.ExamDate>e.EnrollmentEndDate)
 THROW 51102,'Result requires an eligible enrollment in this batch.',1;
 IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.Exams x WITH(HOLDLOCK) ON x.ExamID=i.ExamID WHERE i.MarksObtained>x.TotalMarks)
 THROW 51103,'Score exceeds the exam total.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.trg_Payments_PreventOverpayment ON dbo.Payments AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @limits TABLE(InvoiceID INT PRIMARY KEY,AmountDue DECIMAL(10,2));
 INSERT @limits SELECT f.InvoiceID,f.AmountDue FROM dbo.FeeInvoices f WITH(UPDLOCK,HOLDLOCK)
 JOIN (SELECT DISTINCT InvoiceID FROM inserted) i ON i.InvoiceID=f.InvoiceID;
 IF EXISTS(SELECT 1 FROM @limits f JOIN dbo.Payments p WITH(HOLDLOCK) ON p.InvoiceID=f.InvoiceID
 GROUP BY f.InvoiceID,f.AmountDue HAVING SUM(p.AmountPaid)>f.AmountDue)
 THROW 51104,'Payment exceeds the invoice balance.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.trg_Batches_CheckCapacity ON dbo.Batches AFTER UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted b JOIN dbo.Enrollments e WITH(HOLDLOCK) ON e.BatchID=b.BatchID AND e.EnrollmentStatus='Active'
 GROUP BY b.BatchID,b.Capacity HAVING COUNT_BIG(*)>b.Capacity) THROW 51105,'Capacity is below occupied seats.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.trg_Enrollments_CheckHistory ON dbo.Enrollments AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM dbo.Batches b WITH(UPDLOCK,HOLDLOCK) JOIN (SELECT DISTINCT BatchID FROM inserted)i ON i.BatchID=b.BatchID
 JOIN dbo.Enrollments e WITH(HOLDLOCK) ON e.BatchID=b.BatchID AND e.EnrollmentStatus='Active'
 GROUP BY b.BatchID,b.Capacity HAVING COUNT_BIG(*)>b.Capacity) THROW 51105,'Batch capacity exceeded.',1;
 IF EXISTS(SELECT 1 FROM inserted e JOIN deleted old ON old.EnrollmentID=e.EnrollmentID
 WHERE (old.StudentID<>e.StudentID OR old.BatchID<>e.BatchID) AND
 (EXISTS(SELECT 1 FROM dbo.Attendance a WHERE a.EnrollmentID=e.EnrollmentID) OR
 EXISTS(SELECT 1 FROM dbo.Results r WHERE r.EnrollmentID=e.EnrollmentID) OR
 EXISTS(SELECT 1 FROM dbo.FeeInvoices f WHERE f.EnrollmentID=e.EnrollmentID)))
 THROW 51106,'Enrollment identity is referenced by historical records.',1;
 IF EXISTS(SELECT 1 FROM inserted e JOIN dbo.Attendance a ON a.EnrollmentID=e.EnrollmentID JOIN dbo.ClassSessions s ON s.SessionID=a.SessionID
 WHERE e.BatchID<>s.BatchID OR s.SessionDate<e.EnrollmentDate OR s.SessionDate>e.EnrollmentEndDate)
 OR EXISTS(SELECT 1 FROM inserted e JOIN dbo.Results r ON r.EnrollmentID=e.EnrollmentID JOIN dbo.Exams x ON x.ExamID=r.ExamID
 WHERE e.BatchID<>x.BatchID OR x.ExamDate<e.EnrollmentDate OR x.ExamDate>e.EnrollmentEndDate)
 OR EXISTS(SELECT 1 FROM inserted e JOIN dbo.FeeInvoices i ON i.EnrollmentID=e.EnrollmentID
 WHERE EOMONTH(i.BillingMonth)<e.EnrollmentDate OR i.BillingMonth>e.EnrollmentEndDate)
 THROW 51106,'Enrollment change conflicts with historical records.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.trg_ClassSessions_CheckHistory ON dbo.ClassSessions AFTER UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted s JOIN dbo.Attendance a ON a.SessionID=s.SessionID JOIN dbo.Enrollments e ON e.EnrollmentID=a.EnrollmentID
 WHERE e.BatchID<>s.BatchID OR s.SessionDate<e.EnrollmentDate OR s.SessionDate>e.EnrollmentEndDate)
 THROW 51106,'Session change conflicts with recorded attendance.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.trg_Exams_CheckHistory ON dbo.Exams AFTER UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted x JOIN dbo.Results r ON r.ExamID=x.ExamID JOIN dbo.Enrollments e ON e.EnrollmentID=r.EnrollmentID
 WHERE e.BatchID<>x.BatchID OR x.ExamDate<e.EnrollmentDate OR x.ExamDate>e.EnrollmentEndDate OR r.MarksObtained>x.TotalMarks)
 THROW 51106,'Exam change conflicts with recorded results.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.trg_FeeInvoices_CheckHistory ON dbo.FeeInvoices AFTER UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.InvoiceID=i.InvoiceID
 WHERE i.AmountDue<>d.AmountDue OR i.EnrollmentID<>d.EnrollmentID OR i.BillingMonth<>d.BillingMonth)
 THROW 51106,'The issued charge, enrollment and billing month are fixed.',1;
END;
GO
