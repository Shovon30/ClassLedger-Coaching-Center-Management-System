-- Read-only after setup or migration and scripts 03–05. Select ClassLedgerDB first.
IF DB_NAME() <> N'ClassLedgerDB'
    THROW 51400, 'Select ClassLedgerDB before checking the schema.', 1;

DECLARE @tables TABLE (TableName SYSNAME PRIMARY KEY, TableID INT NULL);
INSERT @tables (TableName) VALUES
    ('Guardians'), ('Students'), ('Teachers'), ('Subjects'), ('Batches'), ('Enrollments'),
    ('ClassSessions'), ('Attendance'), ('FeeInvoices'), ('Payments'), ('Exams'), ('Results');
UPDATE @tables SET TableID = OBJECT_ID(N'dbo.' + TableName, N'U');

SELECT TableName, (SELECT COUNT(*) FROM sys.columns c WHERE c.object_id = t.TableID) AS ColumnsFound
FROM @tables t ORDER BY TableName;

DECLARE @counts TABLE (ObjectKind VARCHAR(25), Expected INT, Actual INT);
INSERT @counts VALUES
    ('Core tables', 12, (SELECT COUNT(TableID) FROM @tables)),
    ('Columns', 66, (SELECT COUNT(*) FROM sys.columns WHERE object_id IN (SELECT TableID FROM @tables))),
    ('Primary keys', 12, (SELECT COUNT(*) FROM sys.key_constraints WHERE type = 'PK' AND parent_object_id IN (SELECT TableID FROM @tables))),
    ('Foreign keys', 13, (SELECT COUNT(*) FROM sys.foreign_keys WHERE parent_object_id IN (SELECT TableID FROM @tables))),
    ('Unique constraints', 4, (SELECT COUNT(*) FROM sys.key_constraints WHERE type = 'UQ' AND parent_object_id IN (SELECT TableID FROM @tables))),
    ('Defaults', 4, (SELECT COUNT(*) FROM sys.default_constraints WHERE parent_object_id IN (SELECT TableID FROM @tables))),
    ('Checks', 16, (SELECT COUNT(*) FROM sys.check_constraints WHERE parent_object_id IN (SELECT TableID FROM @tables))),
    ('Views', 4, (SELECT COUNT(*) FROM sys.views WHERE schema_id = SCHEMA_ID('dbo') AND name IN
        ('vw_StudentEnrollmentDetails','vw_AttendanceSummary','vw_InvoiceBalances','vw_ExamResultDetails'))),
    ('Enabled triggers', 8, (SELECT COUNT(*) FROM sys.triggers WHERE parent_id IN (SELECT TableID FROM @tables) AND is_disabled = 0)),
    ('Procedures', 3, (SELECT COUNT(*) FROM sys.procedures WHERE schema_id = SCHEMA_ID('dbo') AND name IN
        ('usp_CreateEnrollment','usp_IssueInvoice','usp_RecordPayment')));
SELECT ObjectKind, Expected, Actual,
       CASE WHEN Actual = Expected THEN 'Match' ELSE 'Review' END AS Finding FROM @counts;

SELECT name, definition, is_disabled, is_not_trusted FROM sys.check_constraints
WHERE parent_object_id = OBJECT_ID('dbo.Enrollments') ORDER BY name;

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.Enrollments')
        AND name = 'EnrollmentEndDate' AND user_type_id = TYPE_ID('date') AND is_nullable = 1
        AND is_computed = 0 AND default_object_id = 0)
    THROW 51401, 'Expected a nullable DATE column without a default.', 1;

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID('dbo.Enrollments')
        AND name = 'CK_Enrollments_StatusAndDates')
    OR EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id IN (SELECT TableID FROM @tables)
        AND (is_disabled = 1 OR is_not_trusted = 1))
    OR EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id IN (SELECT TableID FROM @tables)
        AND (is_disabled = 1 OR is_not_trusted = 1))
    THROW 51402, 'Review missing status/date check or disabled/untrusted constraints.', 1;

-- An existing installation can carry additional custom checks. Inspect them in SSMS.
IF EXISTS (SELECT 1 FROM @counts WHERE Actual < Expected OR (Actual > Expected AND ObjectKind <> 'Checks'))
    THROW 51403, 'Schema inventory differs from the baseline. Inspect the results before continuing.', 1;

SELECT COUNT(*) AS Enrollments, COUNT(DISTINCT EnrollmentID) AS DistinctEnrollmentIDs
FROM dbo.Enrollments;
SELECT COUNT(*) AS Invoices, SUM(AmountDue) AS Billed FROM dbo.FeeInvoices;
SELECT COUNT(*) AS Payments, SUM(AmountPaid) AS Paid FROM dbo.Payments;
