USE ClassLedgerDB;
GO
CREATE OR ALTER PROCEDURE dbo.usp_CreateEnrollment
 @StudentID INT,@BatchID INT,@EnrollmentDate DATE,@AgreedMonthlyFee DECIMAL(10,2)=NULL
AS
BEGIN
 SET XACT_ABORT ON; SET NOCOUNT ON;
 BEGIN TRY
 BEGIN TRANSACTION;
 DECLARE @capacity INT,@standard DECIMAL(10,2),@status VARCHAR(15),@outcome VARCHAR(30),@id INT;
 SELECT @capacity=Capacity,@standard=MonthlyFee,@status=BatchStatus FROM dbo.Batches WITH(UPDLOCK,HOLDLOCK) WHERE BatchID=@BatchID;
 IF @capacity IS NULL SET @outcome='batch_not_found';
 ELSE IF NOT EXISTS(SELECT 1 FROM dbo.Students WITH(HOLDLOCK) WHERE StudentID=@StudentID) SET @outcome='student_not_found';
 ELSE IF EXISTS(SELECT 1 FROM dbo.Enrollments WHERE StudentID=@StudentID AND BatchID=@BatchID) SET @outcome='duplicate_enrollment';
 ELSE IF @status<>'Active' SET @outcome='batch_inactive';
 ELSE IF (SELECT COUNT_BIG(*) FROM dbo.Enrollments WITH(HOLDLOCK) WHERE BatchID=@BatchID AND EnrollmentStatus='Active')>=@capacity SET @outcome='batch_full';
 ELSE BEGIN
   SET @AgreedMonthlyFee=COALESCE(@AgreedMonthlyFee,@standard);
   INSERT dbo.Enrollments(StudentID,BatchID,EnrollmentDate,AgreedMonthlyFee) VALUES(@StudentID,@BatchID,@EnrollmentDate,@AgreedMonthlyFee);
   SET @id=CONVERT(INT,SCOPE_IDENTITY()); SET @outcome='created';
 END;
 COMMIT;
 SELECT @outcome AS Outcome,@id AS EnrollmentID,@AgreedMonthlyFee AS AgreedMonthlyFee;
 END TRY BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
 END CATCH
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_IssueInvoice @EnrollmentID INT,@BillingMonth DATE,@DueDate DATE AS
BEGIN
 SET XACT_ABORT ON; SET NOCOUNT ON;
 BEGIN TRY
 BEGIN TRANSACTION;
 DECLARE @fee DECIMAL(10,2),@start DATE,@finish DATE,@id INT;
 SELECT @fee=AgreedMonthlyFee,@start=EnrollmentDate,@finish=EnrollmentEndDate FROM dbo.Enrollments WITH(UPDLOCK,HOLDLOCK) WHERE EnrollmentID=@EnrollmentID;
 IF @start IS NULL THROW 51110,'Enrollment not found.',1;
 IF @start>EOMONTH(@BillingMonth) OR @finish<@BillingMonth THROW 51111,'Enrollment does not overlap the billing month.',1;
 INSERT dbo.FeeInvoices(EnrollmentID,BillingMonth,AmountDue,DueDate) VALUES(@EnrollmentID,@BillingMonth,@fee,@DueDate);
 SET @id=CONVERT(INT,SCOPE_IDENTITY());
 COMMIT;
 SELECT @id AS InvoiceID,@fee AS AmountDue;
 END TRY BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
 END CATCH
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_RecordPayment @InvoiceID INT,@AmountPaid DECIMAL(10,2),@PaymentDate DATE,@PaymentMethod VARCHAR(20),@TransactionReference NVARCHAR(100)=NULL AS
BEGIN
 SET XACT_ABORT ON; SET NOCOUNT ON;
 BEGIN TRY
 BEGIN TRANSACTION;
 DECLARE @due DECIMAL(10,2),@id INT;
 SELECT @due=AmountDue FROM dbo.FeeInvoices WITH(UPDLOCK,HOLDLOCK) WHERE InvoiceID=@InvoiceID;
 IF @due IS NULL THROW 51112,'Invoice not found.',1;
 IF @AmountPaid+COALESCE((SELECT SUM(AmountPaid) FROM dbo.Payments WITH(HOLDLOCK) WHERE InvoiceID=@InvoiceID),0)>@due
 THROW 51104,'Payment exceeds the invoice balance.',1;
 INSERT dbo.Payments(InvoiceID,AmountPaid,PaymentDate,PaymentMethod,TransactionReference) VALUES(@InvoiceID,@AmountPaid,@PaymentDate,@PaymentMethod,@TransactionReference);
 SET @id=CONVERT(INT,SCOPE_IDENTITY());
 COMMIT;
 SELECT @id AS PaymentID;
 END TRY BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
 END CATCH
END;
GO
