USE ClassLedgerDB;
GO
SET XACT_ABORT ON;
IF OBJECT_ID('dbo.Guardians') IS NOT NULL THROW 51000, 'Existing schema. Skip setup scripts on your verified database.', 1;
BEGIN TRANSACTION;
CREATE TABLE dbo.Guardians
(
    GuardianID INT IDENTITY(1,1) NOT NULL,
    GuardianName NVARCHAR(100) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    Email NVARCHAR(254) NULL,
    Address NVARCHAR(250) NULL,
    CONSTRAINT PK_Guardians PRIMARY KEY (GuardianID)
);

CREATE TABLE dbo.Students
(
    StudentID INT IDENTITY(1,1) NOT NULL,
    GuardianID INT NOT NULL,
    StudentName NVARCHAR(100) NOT NULL,
    DateOfBirth DATE NULL,
    Phone VARCHAR(20) NULL,
    AdmissionDate DATE NOT NULL,
    StudentStatus VARCHAR(15) NOT NULL CONSTRAINT DF_Students_StudentStatus DEFAULT ('Active'),
    CONSTRAINT PK_Students PRIMARY KEY (StudentID),
    CONSTRAINT FK_Students_Guardians FOREIGN KEY (GuardianID) REFERENCES dbo.Guardians (GuardianID),
    CONSTRAINT CK_Students_StudentStatus CHECK (StudentStatus IN ('Active','Inactive','Graduated'))
);

CREATE TABLE dbo.Teachers
(
    TeacherID INT IDENTITY(1,1) NOT NULL,
    TeacherName NVARCHAR(100) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    Email NVARCHAR(254) NULL,
    JoiningDate DATE NOT NULL,
    TeacherStatus VARCHAR(15) NOT NULL CONSTRAINT DF_Teachers_TeacherStatus DEFAULT ('Active'),
    CONSTRAINT PK_Teachers PRIMARY KEY (TeacherID),
    CONSTRAINT CK_Teachers_TeacherStatus CHECK (TeacherStatus IN ('Active','Inactive'))
);

CREATE TABLE dbo.Subjects
(
    SubjectID INT IDENTITY(1,1) NOT NULL,
    SubjectName NVARCHAR(60) NOT NULL,
    Description NVARCHAR(200) NULL,
    CONSTRAINT PK_Subjects PRIMARY KEY (SubjectID),
    CONSTRAINT UQ_Subjects_SubjectName UNIQUE (SubjectName)
);

CREATE TABLE dbo.Batches
(
    BatchID INT IDENTITY(1,1) NOT NULL,
    SubjectID INT NOT NULL,
    TeacherID INT NOT NULL,
    BatchName NVARCHAR(80) NOT NULL,
    AcademicLevel NVARCHAR(40) NOT NULL,
    MonthlyFee DECIMAL(10,2) NOT NULL,
    Capacity SMALLINT NOT NULL,
    BatchStatus VARCHAR(15) NOT NULL CONSTRAINT DF_Batches_BatchStatus DEFAULT ('Active'),
    CONSTRAINT PK_Batches PRIMARY KEY (BatchID),
    CONSTRAINT FK_Batches_Subjects FOREIGN KEY (SubjectID) REFERENCES dbo.Subjects (SubjectID),
    CONSTRAINT FK_Batches_Teachers FOREIGN KEY (TeacherID) REFERENCES dbo.Teachers (TeacherID),
    CONSTRAINT CK_Batches_MonthlyFee CHECK (MonthlyFee >= 0),
    CONSTRAINT CK_Batches_Capacity CHECK (Capacity > 0),
    CONSTRAINT CK_Batches_BatchStatus CHECK (BatchStatus IN ('Active','Inactive','Completed'))
);

CREATE TABLE dbo.Enrollments
(
    EnrollmentID INT IDENTITY(1,1) NOT NULL,
    StudentID INT NOT NULL,
    BatchID INT NOT NULL,
    EnrollmentDate DATE NOT NULL,
    AgreedMonthlyFee DECIMAL(10,2) NOT NULL,
    EnrollmentStatus VARCHAR(15) NOT NULL CONSTRAINT DF_Enrollments_EnrollmentStatus DEFAULT ('Active'),
    EnrollmentEndDate DATE NULL,
    CONSTRAINT PK_Enrollments PRIMARY KEY (EnrollmentID),
    CONSTRAINT FK_Enrollments_Students FOREIGN KEY (StudentID) REFERENCES dbo.Students (StudentID),
    CONSTRAINT FK_Enrollments_Batches FOREIGN KEY (BatchID) REFERENCES dbo.Batches (BatchID),
    CONSTRAINT UQ_Enrollments_Student_Batch UNIQUE (StudentID, BatchID),
    CONSTRAINT CK_Enrollments_AgreedMonthlyFee CHECK (AgreedMonthlyFee >= 0),
    CONSTRAINT CK_Enrollments_StatusAndDates CHECK ((EnrollmentStatus='Active' AND EnrollmentEndDate IS NULL) OR (EnrollmentStatus IN ('Completed','Withdrawn') AND EnrollmentEndDate IS NOT NULL AND EnrollmentEndDate >= EnrollmentDate))
);

CREATE TABLE dbo.ClassSessions
(
    SessionID INT IDENTITY(1,1) NOT NULL,
    BatchID INT NOT NULL,
    SessionDate DATE NOT NULL,
    StartTime TIME(0) NOT NULL,
    EndTime TIME(0) NOT NULL,
    Topic NVARCHAR(150) NULL,
    CONSTRAINT PK_ClassSessions PRIMARY KEY (SessionID),
    CONSTRAINT FK_ClassSessions_Batches FOREIGN KEY (BatchID) REFERENCES dbo.Batches (BatchID),
    CONSTRAINT UQ_ClassSessions_Batch_Date_Start UNIQUE (BatchID, SessionDate, StartTime),
    CONSTRAINT CK_ClassSessions_TimeRange CHECK (EndTime > StartTime)
);

CREATE TABLE dbo.Attendance
(
    SessionID INT NOT NULL,
    EnrollmentID INT NOT NULL,
    AttendanceStatus VARCHAR(12) NOT NULL,
    Remarks NVARCHAR(200) NULL,
    CONSTRAINT PK_Attendance PRIMARY KEY (SessionID, EnrollmentID),
    CONSTRAINT FK_Attendance_ClassSessions FOREIGN KEY (SessionID) REFERENCES dbo.ClassSessions (SessionID),
    CONSTRAINT FK_Attendance_Enrollments FOREIGN KEY (EnrollmentID) REFERENCES dbo.Enrollments (EnrollmentID),
    CONSTRAINT CK_Attendance_AttendanceStatus CHECK (AttendanceStatus IN ('Present','Absent','Late','Excused'))
);

CREATE TABLE dbo.FeeInvoices
(
    InvoiceID INT IDENTITY(1,1) NOT NULL,
    EnrollmentID INT NOT NULL,
    BillingMonth DATE NOT NULL,
    AmountDue DECIMAL(10,2) NOT NULL,
    DueDate DATE NOT NULL,
    CONSTRAINT PK_FeeInvoices PRIMARY KEY (InvoiceID),
    CONSTRAINT FK_FeeInvoices_Enrollments FOREIGN KEY (EnrollmentID) REFERENCES dbo.Enrollments (EnrollmentID),
    CONSTRAINT UQ_FeeInvoices_Enrollment_Month UNIQUE (EnrollmentID, BillingMonth),
    CONSTRAINT CK_FeeInvoices_BillingMonth CHECK (DAY(BillingMonth)=1),
    CONSTRAINT CK_FeeInvoices_AmountDue CHECK (AmountDue >= 0),
    CONSTRAINT CK_FeeInvoices_DueDate CHECK (DueDate >= BillingMonth)
);

CREATE TABLE dbo.Payments
(
    PaymentID INT IDENTITY(1,1) NOT NULL,
    InvoiceID INT NOT NULL,
    AmountPaid DECIMAL(10,2) NOT NULL,
    PaymentDate DATE NOT NULL,
    PaymentMethod VARCHAR(20) NOT NULL,
    TransactionReference NVARCHAR(100) NULL,
    CONSTRAINT PK_Payments PRIMARY KEY (PaymentID),
    CONSTRAINT FK_Payments_FeeInvoices FOREIGN KEY (InvoiceID) REFERENCES dbo.FeeInvoices (InvoiceID),
    CONSTRAINT CK_Payments_AmountPaid CHECK (AmountPaid > 0),
    CONSTRAINT CK_Payments_PaymentMethod CHECK (PaymentMethod IN ('Cash','Bank Transfer','Mobile Banking'))
);

CREATE TABLE dbo.Exams
(
    ExamID INT IDENTITY(1,1) NOT NULL,
    BatchID INT NOT NULL,
    ExamName NVARCHAR(100) NOT NULL,
    ExamDate DATE NOT NULL,
    TotalMarks DECIMAL(6,2) NOT NULL,
    CONSTRAINT PK_Exams PRIMARY KEY (ExamID),
    CONSTRAINT FK_Exams_Batches FOREIGN KEY (BatchID) REFERENCES dbo.Batches (BatchID),
    CONSTRAINT CK_Exams_TotalMarks CHECK (TotalMarks > 0)
);

CREATE TABLE dbo.Results
(
    ExamID INT NOT NULL,
    EnrollmentID INT NOT NULL,
    MarksObtained DECIMAL(6,2) NOT NULL,
    Remarks NVARCHAR(200) NULL,
    CONSTRAINT PK_Results PRIMARY KEY (ExamID, EnrollmentID),
    CONSTRAINT FK_Results_Exams FOREIGN KEY (ExamID) REFERENCES dbo.Exams (ExamID),
    CONSTRAINT FK_Results_Enrollments FOREIGN KEY (EnrollmentID) REFERENCES dbo.Enrollments (EnrollmentID),
    CONSTRAINT CK_Results_MarksObtained CHECK (MarksObtained >= 0)
);
COMMIT;
