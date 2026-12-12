USE ClassLedgerDB;
GO
SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF EXISTS (SELECT 1 FROM dbo.Guardians WITH (TABLOCKX,HOLDLOCK))
 OR EXISTS (SELECT 1 FROM dbo.Teachers WITH (TABLOCKX,HOLDLOCK))
 OR EXISTS (SELECT 1 FROM dbo.Subjects WITH (TABLOCKX,HOLDLOCK))
 THROW 51001,'Seed requires empty tables.',1;

INSERT dbo.Guardians(GuardianName,Phone,Email) VALUES
('Meera Shah','555-0101','meera@example.test'),('Farah Ahmed','555-0102',NULL),('Lin Wei','555-0103','lin@example.test');
INSERT dbo.Students(GuardianID,StudentName,DateOfBirth,AdmissionDate)
SELECT g.GuardianID,v.n,v.d,v.a FROM (VALUES
('Meera Shah','Asha Shah','20100312','20260825'),('Farah Ahmed','Bilal Ahmed','20100804','20260826'),
('Lin Wei','Chen Wei','20100218','20260827'),('Meera Shah','Diya Shah','20110907','20260921')
)v(g,n,d,a) JOIN dbo.Guardians g ON g.GuardianName=v.g;
INSERT dbo.Teachers(TeacherName,Phone,JoiningDate) VALUES ('Rina Das','555-0201','20260801'),('Omar Malik','555-0202','20260803');
INSERT dbo.Subjects(SubjectName,Description) VALUES ('Mathematics','Algebra and geometry'),('Physics','Mechanics and measurement');
INSERT dbo.Batches(SubjectID,TeacherID,BatchName,AcademicLevel,MonthlyFee,Capacity)
SELECT s.SubjectID,t.TeacherID,v.b,'Secondary',v.f,v.c FROM (VALUES
('Math A','Mathematics','Rina Das',1000,3),('Math B','Mathematics','Rina Das',1000,4),('Physics A','Physics','Omar Malik',600,4)
)v(b,s,t,f,c) JOIN dbo.Subjects s ON s.SubjectName=v.s JOIN dbo.Teachers t ON t.TeacherName=v.t;
INSERT dbo.Enrollments(StudentID,BatchID,EnrollmentDate,AgreedMonthlyFee,EnrollmentStatus,EnrollmentEndDate)
SELECT s.StudentID,b.BatchID,v.d,v.f,v.st,v.e FROM (VALUES
('Asha Shah','Math A','20260901',1000,'Active',NULL),('Bilal Ahmed','Math A','20260901',800,'Active',NULL),
('Chen Wei','Math A','20260905',1000,'Withdrawn','20260920'),('Diya Shah','Math A','20260921',0,'Active',NULL),
('Asha Shah','Physics A','20260901',600,'Active',NULL),('Chen Wei','Physics A','20260901',600,'Active',NULL)
)v(n,b,d,f,st,e) JOIN dbo.Students s ON s.StudentName=v.n JOIN dbo.Batches b ON b.BatchName=v.b;
SELECT e.EnrollmentID,e.BatchID,s.StudentName,b.BatchName INTO #Roster FROM dbo.Enrollments e
JOIN dbo.Students s ON s.StudentID=e.StudentID JOIN dbo.Batches b ON b.BatchID=e.BatchID;
INSERT dbo.ClassSessions(BatchID,SessionDate,StartTime,EndTime,Topic)
SELECT b.BatchID,v.d,v.s,v.e,v.t FROM (VALUES ('Math A','20260920','09:00','10:00','Linear equations'),
('Math A','20260921','09:00','10:00','Simultaneous equations'),('Physics A','20260921','11:00','12:00','Speed and velocity')
)v(b,d,s,e,t) JOIN dbo.Batches b ON b.BatchName=v.b;
INSERT dbo.Attendance(SessionID,EnrollmentID,AttendanceStatus)
SELECT c.SessionID,r.EnrollmentID,v.st FROM (VALUES
('Asha Shah','Math A','20260920','Present'),('Bilal Ahmed','Math A','20260920','Late'),('Chen Wei','Math A','20260920','Excused'),
('Asha Shah','Math A','20260921','Absent'),('Bilal Ahmed','Math A','20260921','Present'),
('Asha Shah','Physics A','20260921','Present'),('Chen Wei','Physics A','20260921','Late')
)v(n,b,d,st) JOIN #Roster r ON r.StudentName=v.n AND r.BatchName=v.b JOIN dbo.ClassSessions c ON c.BatchID=r.BatchID AND c.SessionDate=v.d;
INSERT dbo.FeeInvoices(EnrollmentID,BillingMonth,AmountDue,DueDate)
SELECT e.EnrollmentID,m.d,e.AgreedMonthlyFee,EOMONTH(m.d) FROM dbo.Enrollments e
CROSS JOIN (VALUES (DATEFROMPARTS(2026,9,1)),(DATEFROMPARTS(2026,10,1)))m(d)
WHERE e.EnrollmentDate<=EOMONTH(m.d) AND (e.EnrollmentEndDate IS NULL OR e.EnrollmentEndDate>=m.d);
INSERT dbo.Payments(InvoiceID,AmountPaid,PaymentDate,PaymentMethod,TransactionReference)
SELECT i.InvoiceID,v.a,v.d,v.m,v.ref FROM (VALUES
('Asha Shah','Math A',600,'20260910','Cash',NULL),('Asha Shah','Math A',400,'20260925','Bank Transfer','DEMO-BT-001'),
('Bilal Ahmed','Math A',300,'20260918','Cash',NULL),('Asha Shah','Physics A',600,'20260922','Mobile Banking','DEMO-MB-001'),
('Chen Wei','Physics A',600,'20260928','Bank Transfer','DEMO-BT-002')
)v(n,b,a,d,m,ref) JOIN #Roster r ON r.StudentName=v.n AND r.BatchName=v.b
JOIN dbo.FeeInvoices i ON i.EnrollmentID=r.EnrollmentID AND i.BillingMonth='20260901';
INSERT dbo.Exams(BatchID,ExamName,ExamDate,TotalMarks)
SELECT b.BatchID,v.n,v.d,v.t FROM (VALUES ('Math A','Algebra quiz','20260920',50),('Physics A','Mechanics quiz','20260921',80))v(b,n,d,t)
JOIN dbo.Batches b ON b.BatchName=v.b;
INSERT dbo.Results(ExamID,EnrollmentID,MarksObtained)
SELECT x.ExamID,r.EnrollmentID,v.m FROM (VALUES ('Asha Shah','Math A',40),('Bilal Ahmed','Math A',0),('Chen Wei','Math A',45),('Asha Shah','Physics A',64))v(n,b,m)
JOIN #Roster r ON r.StudentName=v.n AND r.BatchName=v.b JOIN dbo.Exams x ON x.BatchID=r.BatchID;
DROP TABLE #Roster;
COMMIT;
