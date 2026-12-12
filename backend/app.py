"""ClassLedger local operator application. Start from the project root."""

import os
from contextlib import closing, contextmanager
from datetime import date, time
from decimal import Decimal
from pathlib import Path

import pyodbc
from flask import Flask, jsonify, request, send_from_directory
from .model import MASTER, FIELDS, READ, ORDER, Problem, snake, validated

WEB = Path(__file__).resolve().parents[1] / "web"
app = Flask(__name__, static_folder=str(WEB), static_url_path="/assets")
app.config["MAX_CONTENT_LENGTH"] = 1024 * 1024


@app.get("/")
def index():
    return send_from_directory(WEB, "index.html")


def body():
    if not request.is_json:
        raise Problem("Use application/json.", 415)
    return request.get_json(silent=True)


@contextmanager
def database():
    setting = os.environ.get("CLASSLEDGER_CONNECTION_STRING")
    if not setting:
        raise Problem(
            "Set CLASSLEDGER_CONNECTION_STRING and restart Flask.",
            503,
            "database_unavailable",
        )
    with closing(pyodbc.connect(setting, timeout=5, autocommit=False)) as connection:
        connection.timeout = 15
        with connection, closing(connection.cursor()) as cursor:
            if cursor.execute("SELECT DB_NAME()").fetchval() != "ClassLedgerDB":
                raise Problem("Connection must select ClassLedgerDB.", 503)
            yield cursor


def serial(column, value):
    if isinstance(value, (date, time)):
        return value.isoformat()
    if isinstance(value, Decimal):
        return float(value) if column.endswith("Percent") else format(value, ".2f")
    return value


def rows(cursor):
    columns = [c[0] for c in cursor.description]
    return [
        {snake(k): serial(k, v) for k, v in zip(columns, row)}
        for row in cursor.fetchall()
    ]


@app.errorhandler(Problem)
def bad_request(error):
    return jsonify(status="error", code=error.code, message=str(error)), error.status


@app.errorhandler(pyodbc.Error)
def database_error(error):
    diagnostic = str(error)
    rules = [
        (
            "PK_Attendance",
            409,
            "duplicate_attendance",
            "A mark already exists for this enrollment.",
        ),
        (
            "PK_Results",
            409,
            "duplicate_result",
            "A score already exists for this enrollment.",
        ),
        (
            "UQ_ClassSessions",
            409,
            "duplicate_session",
            "This session start is already in use.",
        ),
        (
            "UQ_FeeInvoices",
            409,
            "duplicate_invoice",
            "This enrollment already has an invoice for that month.",
        ),
        (
            "(51101)",
            422,
            "ineligible_enrollment",
            "Attendance requires a matching batch and eligible date.",
        ),
        (
            "(51102)",
            422,
            "ineligible_enrollment",
            "The student was ineligible on the exam date.",
        ),
        ("(51103)", 422, "invalid_marks", "Marks exceed the exam total."),
        ("(51104)", 409, "overpayment", "Payment exceeds the remaining balance."),
        ("(51105)", 409, "batch_full", "Capacity would be exceeded."),
        (
            "(51106)",
            409,
            "historical_conflict",
            "This change would invalidate historical records.",
        ),
        ("(51110)", 404, "enrollment_not_found", "Enrollment not found."),
        ("(51111)", 422, "billing_period", "Enrollment does not overlap that month."),
        ("(51112)", 404, "invoice_not_found", "Invoice not found."),
        ("(2627)", 409, "duplicate", "A record with that key already exists."),
        ("FK_Students_Guardians", 404, "guardian_not_found", "Guardian not found."),
        ("FK_ClassSessions_Batches", 404, "batch_not_found", "Batch not found."),
        ("(547)", 422, "constraint", "Check the referenced record and allowed values."),
        ("(1205)", 409, "retry", "Concurrent change. Refresh the records and retry."),
    ]
    for marker, status, code, message in rules:
        if marker in diagnostic:
            return bad_request(Problem(message, status, code))
    app.logger.error(
        "Database request failed (SQLSTATE %s)", error.args[0] if error.args else "?"
    )
    return bad_request(
        Problem(
            "Database request failed. Check the server connection and setup scripts.",
            503,
        )
    )


@app.get("/api/health")
def health():
    with database():
        return jsonify(status="ok", database="ClassLedgerDB")


@app.get("/api/<path:resource>")
def listing(resource):
    if resource not in READ:
        raise Problem("Resource not found.", 404)
    query = "SELECT * FROM (" + READ[resource] + ") AS items"
    values = []
    term = request.args.get("q", "").strip()
    if term and resource in MASTER:
        name = {
            "guardians": "GuardianName",
            "students": "StudentName",
            "teachers": "TeacherName",
            "subjects": "SubjectName",
            "batches": "BatchName",
        }[resource]
        if len(term) > 100:
            raise Problem("Search is limited to 100 characters.")
        query += f" WHERE CHARINDEX(?,{name})>0"
        values.append(term)
    with database() as c:
        data = rows(c.execute(query + " ORDER BY " + ORDER[resource], values))
    return jsonify({resource.split("/")[-1].replace("-", "_"): data})


def insert_row(c, table, fields):
    columns = ", ".join(fields)
    markers = ", ".join("?" for _ in fields)
    # SCOPE_IDENTITY is retrieved in the same batch, including on tables with triggers.
    c.execute(
        f"SET NOCOUNT ON; INSERT dbo.{table} ({columns}) VALUES ({markers}); SELECT CONVERT(INT,SCOPE_IDENTITY())",
        list(fields.values()),
    )
    return c.fetchval()


def check_student(fields):
    if fields.get("DateOfBirth") and fields["DateOfBirth"] > fields["AdmissionDate"]:
        raise Problem("Birth date must precede or equal admission date.")


@app.post("/api/<resource>")
def create(resource):
    if resource not in MASTER and resource not in (
        "sessions",
        "exams",
        "invoices",
        "enrollments",
    ):
        raise Problem("Resource not found.", 404)
    fields = validated(
        body(), MASTER[resource][2] if resource in MASTER else FIELDS[resource]
    )
    with database() as c:
        if resource in MASTER:
            table, pk, _ = MASTER[resource]
            if resource == "students":
                check_student(fields)
            fields[pk] = insert_row(c, table, fields)
        elif resource == "sessions":
            if fields["EndTime"] <= fields["StartTime"]:
                raise Problem(
                    "End time must be later than start time.", 400, "invalid_time_range"
                )
            fields["SessionID"] = insert_row(c, "ClassSessions", fields)
        elif resource == "exams":
            fields["ExamID"] = insert_row(c, "Exams", fields)
        elif resource == "invoices":
            if (
                fields["BillingMonth"].day != 1
                or fields["DueDate"] < fields["BillingMonth"]
            ):
                raise Problem(
                    "Use the first day of the billing month and a due date on or after it."
                )
            row = c.execute(
                "EXEC dbo.usp_IssueInvoice ?,?,?", list(fields.values())
            ).fetchone()
            fields.update(InvoiceID=row.InvoiceID, AmountDue=row.AmountDue)
        else:
            row = c.execute(
                "EXEC dbo.usp_CreateEnrollment ?,?,?,?", list(fields.values())
            ).fetchone()
            if row.Outcome != "created":
                raise Problem(
                    row.Outcome.replace("_", " ").capitalize() + ".",
                    404 if row.Outcome.endswith("_not_found") else 409,
                    row.Outcome,
                )
            fields.update(
                EnrollmentID=row.EnrollmentID,
                AgreedMonthlyFee=row.AgreedMonthlyFee,
                EnrollmentStatus="Active",
            )
    singular = {"batches": "batch", "invoices": "invoice"}.get(resource, resource[:-1])
    return jsonify({singular: {snake(k): serial(k, v) for k, v in fields.items()}}), 201


@app.patch("/api/<resource>/<int:record_id>")
def edit(resource, record_id):
    if resource not in MASTER:
        raise Problem("Resource not found.", 404)
    table, pk, spec = MASTER[resource]
    fields = validated(body(), spec, partial=True)
    if not fields:
        raise Problem("Supply at least one field.")
    with database() as c:
        current = c.execute(
            f"SELECT * FROM dbo.{table} WITH(UPDLOCK,HOLDLOCK) WHERE {pk}=?", record_id
        ).fetchone()
        if not current:
            raise Problem("Record not found.", 404)
        if resource == "students":
            check_student(
                {
                    "AdmissionDate": current.AdmissionDate,
                    "DateOfBirth": current.DateOfBirth,
                    **fields,
                }
            )
        sets = ", ".join(k + "=?" for k in fields)
        c.execute(
            f"UPDATE dbo.{table} SET {sets} WHERE {pk}=?", [*fields.values(), record_id]
        )
    return jsonify(status="updated")


@app.post("/api/invoices/<int:invoice_id>/payments")
def pay(invoice_id):
    fields = validated(body(), FIELDS["payments"])
    with database() as c:
        payment_id = c.execute(
            "EXEC dbo.usp_RecordPayment ?,?,?,?,?", [invoice_id, *fields.values()]
        ).fetchval()
    return jsonify(
        payment={
            "payment_id": payment_id,
            "invoice_id": invoice_id,
            **{snake(k): serial(k, v) for k, v in fields.items()},
        }
    ), 201


REGISTERS = {
    "sessions": (
        "ClassSessions",
        "SessionID",
        "SessionDate",
        "Attendance",
        "attendance",
        "AttendanceStatus",
    ),
    "exams": ("Exams", "ExamID", "ExamDate", "Results", "results", "MarksObtained"),
}


@app.route("/api/<kind>/<int:record_id>/<detail>", methods=["GET", "POST"])
def register(kind, record_id, detail):
    if kind not in REGISTERS or REGISTERS[kind][4] != detail:
        raise Problem("Resource not found.", 404)
    parent, pk, day, table, _, mark = REGISTERS[kind]
    with database() as c:
        event = c.execute(
            f"SELECT BatchID,{day} FROM dbo.{parent} WITH(HOLDLOCK) WHERE {pk}=?",
            record_id,
        ).fetchone()
        if not event:
            raise Problem("Session or exam not found.", 404)
        if request.method == "GET":
            roster = rows(
                c.execute(
                    f"""SELECT e.EnrollmentID,s.StudentName,m.{mark},m.Remarks
               FROM dbo.Enrollments e JOIN dbo.Students s ON s.StudentID=e.StudentID
               LEFT JOIN dbo.{table} m ON m.{pk}=? AND m.EnrollmentID=e.EnrollmentID
               WHERE e.BatchID=? AND e.EnrollmentDate<=? AND (e.EnrollmentEndDate IS NULL OR e.EnrollmentEndDate>=?)
               ORDER BY s.StudentName,e.EnrollmentID""",
                    record_id,
                    event[0],
                    event[1],
                    event[1],
                )
            )
            return jsonify(records=roster)
        payload = body()
        if (
            not isinstance(payload, dict)
            or set(payload) != {"records"}
            or not isinstance(payload["records"], list)
            or not payload["records"]
        ):
            raise Problem("Supply a nonempty records array.")
        marks = [validated(item, FIELDS[detail]) for item in payload["records"]]
        c.executemany(
            f"INSERT dbo.{table}({pk},EnrollmentID,{mark},Remarks) VALUES(?,?,?,?)",
            [(record_id, *item.values()) for item in marks],
        )
    return jsonify({snake(pk): record_id, "inserted_count": len(marks)}), 201
