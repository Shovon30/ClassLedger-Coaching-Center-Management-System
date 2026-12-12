-- Existing ClassLedgerDB only. Verify a full backup first, then pause writes.
-- Select ClassLedgerDB in a fresh SSMS window. Run the entire file as one batch.
-- A failed run rolls back the column, supplied dates and constraint together.
IF DB_NAME() <> N'ClassLedgerDB' OR @@TRANCOUNT <> 0 OR (@@OPTIONS & 2) <> 0
BEGIN
    RAISERROR('Select ClassLedgerDB in a new window with implicit transactions OFF.', 16, 1);
    RETURN;
END;

SET NOCOUNT ON;
SET XACT_ABORT ON;

-- Leave empty on the first run. On error 51304, use a PRIVATE copy and enter
-- only documented end dates for the reported closed enrollments, then rerun.
-- Example syntax (replace every placeholder with verified values):
-- INSERT @VerifiedDates VALUES (<EnrollmentID>, <StudentID>, <BatchID>, '<YYYYMMDD>');
DECLARE @VerifiedDates TABLE (
    EnrollmentID INT PRIMARY KEY,
    StudentID INT NOT NULL,
    BatchID INT NOT NULL,
    EndDate DATE NOT NULL
);
-- BEGIN VERIFIED INPUT

-- END VERIFIED INPUT

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @enrollments INT = OBJECT_ID(N'dbo.Enrollments', N'U');
    IF @enrollments IS NULL OR EXISTS (
        SELECT 1 FROM (VALUES ('Students'), ('Batches'), ('ClassSessions'), ('Attendance'),
            ('Exams'), ('Results'), ('FeeInvoices'), ('Payments'), ('Teachers'),
            ('Guardians'), ('Subjects')) required(TableName)
        WHERE OBJECT_ID(N'dbo.' + required.TableName, N'U') IS NULL
    )
        THROW 51301, 'Expected the existing 12 ClassLedger tables. Check the database and permissions.', 1;

    -- Refuse a different legacy layout. Never coerce an existing date column.
    IF EXISTS (
        SELECT 1 FROM (VALUES
            ('EnrollmentID', 'int'), ('StudentID', 'int'), ('BatchID', 'int'),
            ('EnrollmentDate', 'date'), ('EnrollmentStatus', 'varchar'), ('AgreedMonthlyFee', 'decimal')
        ) required(ColumnName, TypeName)
        LEFT JOIN sys.columns c ON c.object_id = @enrollments AND c.name = required.ColumnName
        WHERE c.column_id IS NULL OR TYPE_NAME(c.user_type_id) <> required.TypeName
            OR c.is_nullable = 1 OR c.is_computed = 1
            OR (c.name = 'EnrollmentStatus' AND c.max_length <> 15)
            OR (c.name = 'AgreedMonthlyFee' AND (c.precision <> 10 OR c.scale <> 2))
    ) OR EXISTS (
        SELECT 1 FROM sys.columns WHERE object_id = @enrollments AND name = 'EnrollmentEndDate'
        AND (user_type_id <> TYPE_ID('date') OR is_nullable = 0 OR is_computed = 1 OR default_object_id <> 0)
    )
        THROW 51302, 'Unexpected Enrollments definition. Compare with 01_tables.sql before continuing.', 1;

    -- Build a candidate date range for every row under a stable lock. All
    -- references to the optional column compile only when it exists.
    SELECT EnrollmentID, StudentID, BatchID, EnrollmentStatus, EnrollmentDate,
           CAST(NULL AS DATE) AS CurrentEnd, CAST(NULL AS DATE) AS ProposedEnd
    INTO #G1EnrollmentDates
    FROM dbo.Enrollments WITH (TABLOCKX, HOLDLOCK);

    DECLARE @addColumn BIT = CASE WHEN COL_LENGTH('dbo.Enrollments','EnrollmentEndDate') IS NULL THEN 1 ELSE 0 END;
    IF @addColumn = 0
        EXEC sys.sp_executesql N'
            UPDATE d SET CurrentEnd = e.EnrollmentEndDate
            FROM #G1EnrollmentDates d JOIN dbo.Enrollments e ON e.EnrollmentID = d.EnrollmentID;';

    IF EXISTS (
        SELECT 1 FROM @VerifiedDates v
        LEFT JOIN #G1EnrollmentDates d ON d.EnrollmentID = v.EnrollmentID
        WHERE d.EnrollmentID IS NULL OR d.StudentID <> v.StudentID OR d.BatchID <> v.BatchID
            OR d.EnrollmentStatus NOT IN ('Completed','Withdrawn') OR d.CurrentEnd <> v.EndDate
    )
        THROW 51303, 'Verified input conflicts with an ID, status or existing end date. Check the original record.', 1;

    UPDATE d SET ProposedEnd = COALESCE(d.CurrentEnd, v.EndDate)
    FROM #G1EnrollmentDates d LEFT JOIN @VerifiedDates v ON v.EnrollmentID = d.EnrollmentID;

    SELECT d.EnrollmentID, d.StudentID, d.BatchID, d.EnrollmentStatus, d.EnrollmentDate,
           d.CurrentEnd, d.ProposedEnd, issue.Reason
    FROM #G1EnrollmentDates d
    CROSS APPLY (SELECT CASE
        WHEN d.EnrollmentStatus NOT IN ('Active','Completed','Withdrawn') THEN 'Unknown enrollment status'
        WHEN d.EnrollmentStatus = 'Active' AND d.ProposedEnd IS NOT NULL THEN 'Active enrollment has an end date'
        WHEN d.EnrollmentStatus <> 'Active' AND d.ProposedEnd IS NULL THEN 'Verified end date required'
        WHEN d.ProposedEnd < d.EnrollmentDate THEN 'End date precedes enrollment'
        WHEN EXISTS (
            SELECT 1 FROM dbo.Attendance a WITH (HOLDLOCK)
            JOIN dbo.ClassSessions s WITH (HOLDLOCK) ON s.SessionID = a.SessionID
            WHERE a.EnrollmentID = d.EnrollmentID AND
                (s.BatchID <> d.BatchID OR s.SessionDate < d.EnrollmentDate OR s.SessionDate > d.ProposedEnd)
        ) THEN 'Attendance conflicts with batch or enrollment period'
        WHEN EXISTS (
            SELECT 1 FROM dbo.Results r WITH (HOLDLOCK)
            JOIN dbo.Exams x WITH (HOLDLOCK) ON x.ExamID = r.ExamID
            WHERE r.EnrollmentID = d.EnrollmentID AND
                (x.BatchID <> d.BatchID OR x.ExamDate < d.EnrollmentDate OR x.ExamDate > d.ProposedEnd)
        ) THEN 'Exam result conflicts with batch or enrollment period'
        WHEN EXISTS (
            SELECT 1 FROM dbo.FeeInvoices f WITH (HOLDLOCK) WHERE f.EnrollmentID = d.EnrollmentID
            AND (EOMONTH(f.BillingMonth) < d.EnrollmentDate OR f.BillingMonth > d.ProposedEnd)
        ) THEN 'Invoice month outside enrollment period'
    END AS Reason) issue
    WHERE issue.Reason IS NOT NULL
    ORDER BY d.EnrollmentID;
    IF @@ROWCOUNT > 0
        THROW 51304, 'Review the reported enrollments. Resolve each discrepancy using original records and rerun.', 1;

    -- A same-named custom check must never be silently replaced or trusted.
    -- This is the catalog expression produced by the packaged 01_tables.sql.
    DECLARE @checkID INT = OBJECT_ID(N'dbo.CK_Enrollments_StatusAndDates', N'C');
    DECLARE @expected NVARCHAR(500) =
        N'([EnrollmentStatus]=''Active'' AND [EnrollmentEndDate] IS NULL OR ([EnrollmentStatus]=''Withdrawn'' OR [EnrollmentStatus]=''Completed'') AND [EnrollmentEndDate] IS NOT NULL AND [EnrollmentEndDate]>=[EnrollmentDate])';
    IF @checkID IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM sys.check_constraints WHERE object_id = @checkID AND parent_object_id = @enrollments
            AND definition COLLATE Latin1_General_100_BIN2 = @expected AND is_not_for_replication = 0
    )
        THROW 51305, 'Existing status/date constraint differs from the packaged rule. Review its definition manually.', 1;

    IF @addColumn = 1
        ALTER TABLE dbo.Enrollments ADD EnrollmentEndDate DATE NULL;

    DECLARE @filled INT = 0;
    IF EXISTS (SELECT 1 FROM #G1EnrollmentDates WHERE CurrentEnd IS NULL AND ProposedEnd IS NOT NULL)
        EXEC sys.sp_executesql N'
            UPDATE e SET EnrollmentEndDate = d.ProposedEnd
            FROM dbo.Enrollments e JOIN #G1EnrollmentDates d ON d.EnrollmentID = e.EnrollmentID
            WHERE e.EnrollmentEndDate IS NULL AND d.ProposedEnd IS NOT NULL;
            SET @filled = @@ROWCOUNT;', N'@filled INT OUTPUT', @filled OUTPUT;

    IF @checkID IS NULL
        EXEC sys.sp_executesql N'
            ALTER TABLE dbo.Enrollments WITH CHECK ADD CONSTRAINT CK_Enrollments_StatusAndDates CHECK (
                (EnrollmentStatus = ''Active'' AND EnrollmentEndDate IS NULL)
                OR (EnrollmentStatus IN (''Completed'',''Withdrawn'') AND EnrollmentEndDate IS NOT NULL
                    AND EnrollmentEndDate >= EnrollmentDate));';
    ELSE IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE object_id = @checkID AND (is_disabled = 1 OR is_not_trusted = 1))
        ALTER TABLE dbo.Enrollments WITH CHECK CHECK CONSTRAINT CK_Enrollments_StatusAndDates;

    -- The trusted combined check now covers all three status values. Retire
    -- only the exact legacy rule. Keep custom or differently named checks.
    IF EXISTS (
        SELECT 1 FROM sys.check_constraints
        WHERE parent_object_id = @enrollments AND name = 'CK_Enrollments_EnrollmentStatus'
          AND definition COLLATE Latin1_General_100_BIN2 =
              N'([EnrollmentStatus]=''Withdrawn'' OR [EnrollmentStatus]=''Completed'' OR [EnrollmentStatus]=''Active'')'
    )
        ALTER TABLE dbo.Enrollments DROP CONSTRAINT CK_Enrollments_EnrollmentStatus;

    DROP TABLE #G1EnrollmentDates;
    COMMIT;
    SELECT 'Migration 001 complete' AS Result, @addColumn AS ColumnAdded, @filled AS VerifiedDatesApplied;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
