"""Whitelisted input fields and read models. SQL identifiers originate here."""

from datetime import date, time
from decimal import Decimal
import re


class Problem(Exception):
    def __init__(self, message, status=400, code="validation_error"):
        super().__init__(message)
        self.status, self.code = status, code


def snake(name):
    return re.sub(r"(?<=[a-z0-9])(?=[A-Z])", "_", name).lower()


# Field specifications are SQL column name, input type and optional default.
MASTER = {
    "guardians": (
        "Guardians",
        "GuardianID",
        [
            ("GuardianName", "text100"),
            ("Phone", "ascii20"),
            ("Email", "text254", None),
            ("Address", "text250", None),
        ],
    ),
    "students": (
        "Students",
        "StudentID",
        [
            ("StudentName", "text100"),
            ("GuardianID", "id"),
            ("AdmissionDate", "date"),
            ("DateOfBirth", "date", None),
            ("Phone", "ascii20", None),
            ("StudentStatus", "Active|Inactive|Graduated", "Active"),
        ],
    ),
    "teachers": (
        "Teachers",
        "TeacherID",
        [
            ("TeacherName", "text100"),
            ("Phone", "ascii20"),
            ("JoiningDate", "date"),
            ("Email", "text254", None),
            ("TeacherStatus", "Active|Inactive", "Active"),
        ],
    ),
    "subjects": (
        "Subjects",
        "SubjectID",
        [("SubjectName", "text60"), ("Description", "text200", None)],
    ),
    "batches": (
        "Batches",
        "BatchID",
        [
            ("BatchName", "text80"),
            ("SubjectID", "id"),
            ("TeacherID", "id"),
            ("AcademicLevel", "text40"),
            ("MonthlyFee", "money"),
            ("Capacity", "capacity"),
            ("BatchStatus", "Active|Inactive|Completed", "Active"),
        ],
    ),
}
FIELDS = {
    "enrollments": [
        ("StudentID", "id"),
        ("BatchID", "id"),
        ("EnrollmentDate", "date"),
        ("AgreedMonthlyFee", "money", None),
    ],
    "sessions": [
        ("BatchID", "id"),
        ("SessionDate", "date"),
        ("StartTime", "time"),
        ("EndTime", "time"),
        ("Topic", "text150", None),
    ],
    "invoices": [("EnrollmentID", "id"), ("BillingMonth", "date"), ("DueDate", "date")],
    "payments": [
        ("AmountPaid", "positive_money"),
        ("PaymentDate", "date"),
        ("PaymentMethod", "Cash|Bank Transfer|Mobile Banking"),
        ("TransactionReference", "text100", None),
    ],
    "exams": [
        ("BatchID", "id"),
        ("ExamName", "text100"),
        ("ExamDate", "date"),
        ("TotalMarks", "positive_marks"),
    ],
    "attendance": [
        ("EnrollmentID", "id"),
        ("AttendanceStatus", "Present|Absent|Late|Excused"),
        ("Remarks", "text200", None),
    ],
    "results": [
        ("EnrollmentID", "id"),
        ("MarksObtained", "marks"),
        ("Remarks", "text200", None),
    ],
}


def convert(value, kind):
    if kind in ("id", "capacity"):
        limit = 32767 if kind == "capacity" else 2147483647
        if type(value) is int and 1 <= value <= limit:
            return value
    elif kind == "date" and isinstance(value, str):
        parsed = date.fromisoformat(value)
        if parsed.isoformat() == value:
            return parsed
    elif (
        kind == "time"
        and isinstance(value, str)
        and re.fullmatch(r"\d{2}:\d{2}(:\d{2})?", value)
    ):
        return time.fromisoformat(value)
    elif kind in ("marks", "positive_marks", "money", "positive_money"):
        width = 4 if "marks" in kind else 8
        if re.fullmatch(rf"[0-9]{{1,{width}}}(\.[0-9]{{1,2}})?", str(value)):
            number = Decimal(str(value))
            if not kind.startswith("positive") or number > 0:
                return number
    elif "|" in kind:
        if value in kind.split("|"):
            return value
    elif kind.startswith(("text", "ascii")) and isinstance(value, str):
        value = value.strip()
        limit = int(re.search(r"\d+", kind)[0])
        if (
            value
            and len(value.encode("utf-16-le")) // 2 <= limit
            and (not kind.startswith("ascii") or value.isascii())
        ):
            return value
    raise ValueError("invalid field")


def validated(data, fields, partial=False):
    if not isinstance(data, dict):
        raise Problem("Send a JSON object.")
    allowed = {snake(f[0]) for f in fields}
    if data.keys() - allowed:
        raise Problem("Unknown field: " + ", ".join(sorted(data.keys() - allowed)))
    out = {}
    for spec in fields:
        column, kind = spec[:2]
        key = snake(column)
        if key not in data and partial:
            continue
        value = data.get(key, spec[2] if len(spec) > 2 else None)
        if len(spec) > 2 and spec[2] is None and (value is None or value == ""):
            out[column] = None
            continue
        try:
            out[column] = convert(value, kind)
        except (ValueError, TypeError):
            raise Problem("Invalid or missing " + key + ".") from None
    return out


READ = {
    "guardians": "SELECT * FROM dbo.Guardians",
    "teachers": "SELECT * FROM dbo.Teachers",
    "subjects": "SELECT * FROM dbo.Subjects",
    "students": "SELECT s.*,g.GuardianName FROM dbo.Students s JOIN dbo.Guardians g ON g.GuardianID=s.GuardianID",
    "batches": """SELECT b.*,s.SubjectName,t.TeacherName,(SELECT COUNT(*) FROM dbo.Enrollments e
 WHERE e.BatchID=b.BatchID AND e.EnrollmentStatus='Active') AS ActiveEnrollments FROM dbo.Batches b
 JOIN dbo.Subjects s ON s.SubjectID=b.SubjectID JOIN dbo.Teachers t ON t.TeacherID=b.TeacherID""",
    "enrollments": "SELECT * FROM dbo.vw_StudentEnrollmentDetails",
    "sessions": """SELECT c.*,b.BatchName FROM dbo.ClassSessions c JOIN dbo.Batches b ON b.BatchID=c.BatchID""",
    "exams": "SELECT x.*,b.BatchName FROM dbo.Exams x JOIN dbo.Batches b ON b.BatchID=x.BatchID",
    "invoices": "SELECT * FROM dbo.vw_InvoiceBalances",
    "payments": """SELECT p.*,f.StudentName,f.BatchName,f.BillingMonth FROM dbo.Payments p JOIN dbo.vw_InvoiceBalances f ON f.InvoiceID=p.InvoiceID""",
    "reports/attendance": "SELECT *,CAST(CASE WHEN IncompleteRegisters>0 THEN 1 ELSE 0 END AS BIT) AS IsProvisional FROM dbo.vw_AttendanceSummary",
    "reports/outstanding-fees": "SELECT * FROM dbo.vw_InvoiceBalances WHERE Balance>0",
    "reports/results": "SELECT * FROM dbo.vw_ExamResultDetails",
}
READ["reports/payments"] = READ["payments"]
ORDER = {
    "guardians": "GuardianName, GuardianID",
    "students": "StudentName, StudentID",
    "teachers": "TeacherName, TeacherID",
    "subjects": "SubjectName, SubjectID",
    "batches": "BatchName, BatchID",
    "enrollments": "StudentName,BatchName",
    "sessions": "SessionDate DESC,StartTime,SessionID",
    "exams": "ExamDate DESC, ExamID",
    "invoices": "BillingMonth DESC, StudentName, BatchName",
    "payments": "PaymentDate DESC, PaymentID",
    "reports/payments": "PaymentDate DESC,PaymentID",
    "reports/attendance": "BatchName,StudentName,EnrollmentID",
    "reports/results": "ExamDate DESC,ExamID,StudentName",
    "reports/outstanding-fees": "DueDate,InvoiceID",
}
