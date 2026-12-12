"""Group 1 acceptance tests. Use a separate empty SQL Server instance for each scenario."""
import argparse
import os
from pathlib import Path
import re

import pyodbc

ROOT = Path(__file__).resolve().parents[1]
SQL = ROOT / "database"
MIGRATION = (SQL / "migrations/001_add_enrollment_end_date.sql").read_text(encoding="utf-8")
INPUT_MARKER = "-- BEGIN VERIFIED INPUT"
CHECKS = (ROOT / "tests/sql/01_schema_checks.sql").read_text(encoding="utf-8")


def execute(db, script):
    """SSMS GO separates batches. Consume every result to surface delayed SQL errors."""
    results = []
    for batch in re.split(r"^GO\s*$", script, flags=re.MULTILINE | re.IGNORECASE):
        if not batch.strip():
            continue
        cursor = db.execute(batch)
        try:
            while True:
                if cursor.description:
                    results.append([tuple(row) for row in cursor.fetchall()])
                if not cursor.nextset():
                    break
        finally:
            cursor.close()
    return results


def expect_failure(db, script, number):
    try:
        execute(db, script)
    except pyodbc.Error as error:
        if f"({number})" not in str(error):
            raise
        assert db.execute("SELECT @@TRANCOUNT").fetchval() == 0
        return
    raise AssertionError(f"Expected SQL Server error {number}")


def snapshot(db):
    """Compare all rows, including keys and relationships, in the isolated fixture."""
    names = db.execute("SELECT name FROM sys.tables WHERE schema_id = SCHEMA_ID('dbo')").fetchall()
    assert len(names) == 12
    return {
        name: sorted(tuple(row) for row in db.execute(f"SELECT * FROM dbo.[{name}]"))
        for (name,) in names
    }


def legacy_schema(ddl):
    # Construct the older variant in memory. The packaged DDL stays intact.
    column = "    EnrollmentEndDate DATE NULL,\n"
    assert ddl.count(column) == 1
    ddl = ddl.replace(column, "")
    ddl, edits = re.subn(
        r"    CONSTRAINT CK_Enrollments_StatusAndDates CHECK .*",
        "    CONSTRAINT CK_Enrollments_EnrollmentStatus CHECK "
        "(EnrollmentStatus IN ('Active','Completed','Withdrawn'))",
        ddl,
    )
    assert edits == 1 and "EnrollmentEndDate" not in ddl
    return ddl


def check_legacy(db, scenario):
    execute(db, """
        INSERT dbo.Guardians(GuardianName,Phone) VALUES ('Guardian','555');
        INSERT dbo.Students(GuardianID,StudentName,AdmissionDate)
            VALUES (1,'One','20260901'),(1,'Two','20260901'),(1,'Three','20260901');
        INSERT dbo.Teachers(TeacherName,Phone,JoiningDate) VALUES ('Teacher','555','20260801');
        INSERT dbo.Subjects(SubjectName) VALUES ('Test');
        INSERT dbo.Batches(SubjectID,TeacherID,BatchName,AcademicLevel,MonthlyFee,Capacity)
            VALUES (1,1,'Group 1','Test',500,3);
        INSERT dbo.Enrollments(StudentID,BatchID,EnrollmentDate,AgreedMonthlyFee)
            VALUES (1,1,'20260901',500);
    """)
    verified = ""
    if scenario == "closed":
        execute(db, """
            INSERT dbo.Enrollments(StudentID,BatchID,EnrollmentDate,AgreedMonthlyFee,EnrollmentStatus)
                VALUES (2,1,'20260901',500,'Withdrawn'),(3,1,'20260901',500,'Completed');
            INSERT dbo.ClassSessions(BatchID,SessionDate,StartTime,EndTime)
                VALUES (1,'20260920','09:00','10:00');
            INSERT dbo.Attendance(SessionID,EnrollmentID,AttendanceStatus) VALUES (1,2,'Late');
            INSERT dbo.Exams(BatchID,ExamName,ExamDate,TotalMarks) VALUES (1,'Quiz','20260919',10);
            INSERT dbo.Results(ExamID,EnrollmentID,MarksObtained) VALUES (1,3,0);
            INSERT dbo.FeeInvoices(EnrollmentID,BillingMonth,AmountDue,DueDate)
                VALUES (3,'20260901',500,'20260930');
            INSERT dbo.Payments(InvoiceID,AmountPaid,PaymentDate,PaymentMethod)
                VALUES (1,250,'20260911','Cash');
        """)
        # Known fixture dates. Evidence for real students must come from the operator.
        verified = "INSERT @VerifiedDates VALUES (2,2,1,'20260920'),(3,3,1,'20260919');"
        before = snapshot(db)
        for inputs, error in [
            ("", 51304),
            (verified.replace("2,2,1", "2,1,1"), 51303),
            (verified.replace("20260920", "20260831"), 51304),
            (verified.replace("20260920", "20260919"), 51304),
            (verified.replace("20260919", "20260918"), 51304),
        ]:
            expect_failure(db, MIGRATION.replace(INPUT_MARKER, inputs), error)
            assert snapshot(db) == before
            assert db.execute("SELECT COL_LENGTH('dbo.Enrollments','EnrollmentEndDate')").fetchval() is None
        execute(db, "UPDATE dbo.FeeInvoices SET BillingMonth='20261001', DueDate='20261031'")
        expect_failure(db, MIGRATION.replace(INPUT_MARKER, verified), 51304)
        execute(db, "UPDATE dbo.FeeInvoices SET BillingMonth='20260901', DueDate='20260930'")
        assert snapshot(db) == before
        print("PASS missing dates, ID mismatch, date order, attendance, exam and invoice conflicts")

    before = snapshot(db)
    script = MIGRATION.replace(INPUT_MARKER, verified)
    expected = [None, "2026-09-20", "2026-09-19"] if verified else [None]
    # Simulate an interruption after installing the new constraint and before commit.
    interrupted = script.replace(
        "DROP TABLE #G1EnrollmentDates;", "THROW 51450, 'Test rollback', 1;"
    )
    expect_failure(db, interrupted, 51450)
    assert snapshot(db) == before
    assert db.execute("SELECT COL_LENGTH('dbo.Enrollments','EnrollmentEndDate')").fetchval() is None
    assert db.execute("SELECT OBJECT_ID('dbo.CK_Enrollments_EnrollmentStatus','C')").fetchval()
    result = execute(db, script)[-1][0]
    assert result == ("Migration 001 complete", True, len(expected) - 1)
    after = snapshot(db)
    assert [str(r[-1]) if r[-1] else None for r in after["Enrollments"]] == expected
    after["Enrollments"] = [r[:-1] for r in after["Enrollments"]]
    assert before == after
    if verified:
        expect_failure(db, script.replace("20260920", "20260921"), 51303)
    assert execute(db, script)[-1][0] == ("Migration 001 complete", False, 0)
    print("PASS rollback, upgrade, history preservation and rerun")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("scenario", choices=["fresh", "active", "closed"])
    scenario = parser.parse_args().scenario
    if not __debug__:
        raise RuntimeError("Run with normal Python assertions enabled.")
    setting = os.environ["CLASSLEDGER_TEST_CONNECTION_STRING"]
    db = pyodbc.connect(setting, autocommit=True, timeout=10)
    try:
        if db.execute("SELECT DB_NAME()").fetchval() != "master":
            raise RuntimeError("Use master on a disposable SQL Server instance.")
        if db.execute("SELECT COUNT(*) FROM sys.databases WHERE database_id > 4").fetchval():
            raise RuntimeError("This test requires an empty disposable instance.")
        print("SQL Server", db.execute("SELECT CONVERT(varchar(32),SERVERPROPERTY('ProductVersion'))").fetchval(), scenario)
        expect_failure(db, MIGRATION, 50000)
        execute(db, (SQL / "00_database.sql").read_text())
        ddl = (SQL / "01_tables.sql").read_text()
        if scenario == "fresh":
            execute(db, ddl)
            execute(db, (SQL / "02_seed.sql").read_text())
            assert sum(map(len, snapshot(db).values())) == 52
        else:
            execute(db, legacy_schema(ddl))
            check_legacy(db, scenario)
        for name in ["03_views.sql", "04_integrity.sql", "05_workflows.sql"]:
            execute(db, (SQL / name).read_text())
        before = snapshot(db)
        for _ in range(2):
            assert execute(db, MIGRATION)[-1][0] == ("Migration 001 complete", False, 0)
        expect_failure(db, """
            UPDATE dbo.Enrollments SET EnrollmentEndDate = EnrollmentDate
            WHERE EnrollmentStatus = 'Active';
        """, 547)
        assert snapshot(db) == before
        checks = execute(db, CHECKS)
        assert all(expected == actual for _, expected, actual, _ in checks[1])
        print("PASS current schema, trusted constraints, repeatability and unchanged rows")
        print("Inventory", [(r[0], r[2]) for r in checks[1]])
    finally:
        db.close()


if __name__ == "__main__":
    main()
