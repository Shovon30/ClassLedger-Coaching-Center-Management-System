# ClassLedger product and technical requirements

**Version 1.1 · Group 1 schema baseline**

ClassLedger is a DBMS semester project for one small coaching center in Bangladesh. The application uses SQL Server, Flask, pyodbc, HTML5, CSS3 and vanilla JavaScript. This document defines the product and relational design. See the [project instructions](../PROJECT_INSTRUCTIONS.md) for the approval workflow and [verification record](Verification.md) for completed tests.

The physical reference is [01_tables.sql](../database/01_tables.sql). The [existing-database migration](../database/migrations/001_add_enrollment_end_date.sql) upgrades compatible earlier Enrollments definitions. [Setup instructions](../README.md) cover both installation paths.

## Document map

- [Confirmed decisions and scope](#0-confirmed-decisions-and-scope-baseline)
- [Product Requirements Document (PRD)](#1-product-requirements-document-prd)
- [Technical Requirements Document (TRD)](#2-technical-requirements-document-trd)
- [DBMS laboratory coverage](#3-dbms-laboratory-coverage-matrix)
- [Phased implementation roadmap](#4-phased-implementation-roadmap)
- [Project instructions](../PROJECT_INSTRUCTIONS.md)
- [Risks and deferred decisions](#6-risks-limitations-and-deferred-decisions)

## 0. Confirmed decisions and scope baseline

| Decision | Confirmed direction |
|---|---|
| Project name | **ClassLedger** |
| Organization type | One small coaching center |
| Project size | Small; essential features only |
| Database | Microsoft SQL Server, managed through SSMS |
| Frontend | HTML5, CSS3 and Vanilla JavaScript |
| Backend | Python with Flask |
| Database connectivity | pyodbc and parameterized T-SQL |
| UI timing | Build only after the database work is stable |
| Phaser | Not used; it is a game framework and adds no value to this administrative system |
| Java Swing | Not used in the selected architecture |
| ORM | Avoid initially; use visible T-SQL through pyodbc to keep the DBMS work explicit |
| Branches | Single coaching center only |
| Initial app user model | One local administrator/operator; multi-user authentication is deferred |

**Important distinction:** HTML, CSS and JavaScript may be placed in one `index.html` file technically, but the maintainable project should keep CSS and JavaScript in separate files. The Python backend runs separately from the browser and communicates with the frontend over HTTP using JSON. Python and SQL Server do not run inside `index.html`.

## 1. Product Requirements Document (PRD)

### 1.1 Product summary

ClassLedger is a small web-based coaching center management system backed by a relational SQL Server database. It centralizes student and guardian records, teachers, subjects, batches, enrollments, class sessions, attendance, monthly fee invoices, payment transactions, examinations and student results.

SQL Server holds the relational data, integrity checks and reports. The browser uses the local Flask API for the operator workflows.

### 1.2 Problem statement

Small coaching centers often maintain student details, batch lists, attendance, tuition payments and examination marks in paper registers or separate spreadsheets. This can cause duplicated records, inconsistent updates, time-consuming searches, mistakes in fee tracking and difficulty producing accurate attendance or academic reports.

ClassLedger addresses this by maintaining connected records in one relational database and providing controlled operations and reports over those records.

### 1.3 Product goals

1. Maintain centralized student, guardian and teacher information.
2. Organize subjects, batches and class sessions.
3. Enroll students into batches and prevent duplicate enrollment.
4. Record attendance for each class session.
5. Generate monthly fee invoices and record full or partial payments.
6. Record examinations and student marks.
7. Produce useful summaries for attendance, fees and academic performance.
8. Demonstrate the SQL Server concepts covered by the DBMS laboratory syllabus.
9. Keep the project small enough to finish and explain confidently in a semester demonstration.

### 1.4 Target users and roles

| User / stakeholder | MVP responsibility |
|---|---|
| Administrator / operator | Manages students, guardians, teachers, subjects, batches, enrollment, sessions, fees, exams and reports |
| Teacher | Operational stakeholder; teacher-facing login and self-service screens are deferred |
| Accounts assistant | Operational stakeholder; separate accounts login and fine-grained application permissions are deferred |
| Project developer / student | Designs, implements, tests and documents the database and application |
| Course instructor | Reviews DBMS concepts, implementation evidence and project demonstration |

For the initial web demonstration, assume a single local administrator/operator. SQL Server database roles and GRANT/REVOKE/DENY statements will still be demonstrated directly in SSMS for the DCL lab task. Do not claim that database roles alone provide a complete multi-user web authentication system.

### 1.5 Scope

#### In scope - minimum viable project

- Create and maintain guardian and student records.
- Create and maintain teacher and subject records.
- Create batches, assign one subject and one teacher to each batch, and define monthly fee and capacity.
- Enroll a student into one or more batches.
- Create class-session records for a batch.
- Record attendance for each enrolled student in a class session.
- Create monthly fee invoices for enrollments.
- Record one or more payments against an invoice, including partial payments.
- Create batch examinations and record student results.
- Search records and generate SQL-based summary reports.
- Demonstrate DDL, DML, DQL, DCL, TCL, built-in functions, set operators, JOINs, nested queries, views, triggers and control structures.

#### Out of scope for the initial release

- Multiple branches or franchise management.
- Student/guardian mobile application or portal.
- Online payment gateway integration.
- SMS, WhatsApp or email notification services.
- Biometric attendance.
- Teacher salary and payroll management.
- Transport, hostel or inventory management.
- AI-based performance prediction.
- Public cloud deployment or production hosting.
- Multi-role application authentication and password-reset workflows.
- Complex accounting, discounts, scholarships or tax management beyond a simple agreed monthly fee.

These items must not be added during the MVP unless the project owner explicitly changes the scope.

### 1.6 Functional requirements

All fees and payments use BDT. Approved corrections for eligibility, report status, register editing and currency presentation are tracked in the [correction sequence](../PROJECT_INSTRUCTIONS.md#approved-correction-sequence). Their implementation status is recorded separately.

| ID | Priority | Requirement | Acceptance evidence |
|---|---|---|---|
| FR-01 | Must | Create, view, update and search guardian records | Valid guardian records can be maintained without duplicate primary keys |
| FR-02 | Must | Create, view, update and search student records linked to a guardian | Every student references an existing guardian |
| FR-03 | Must | Maintain teacher and subject records | Records can be inserted, listed and updated |
| FR-04 | Must | Create and maintain batches with one subject, one teacher, capacity and standard monthly fee | Each batch references valid subject and teacher records |
| FR-05 | Must | Enroll students into batches | One enrollment per student and batch. Respect capacity and record the participation period |
| FR-06 | Must | Create class sessions for batches | Each session belongs to one existing batch and has a valid time range |
| FR-07 | Must | Record attendance for enrolled students in a class session | Duplicate attendance and cross-batch attendance are rejected |
| FR-08 | Must | Create one monthly invoice per enrollment per billing month | Duplicate enrollment-month invoice is rejected |
| FR-09 | Must | Record full or partial invoice payments | Payment history is retained and total payments cannot exceed the invoice amount due |
| FR-10 | Must | Create examinations for a batch and record student results | A student result is accepted only for an enrollment in that exam's batch; marks cannot exceed total marks |
| FR-11 | Must | Generate attendance, outstanding-fee, payment and result reports | Reports return correct values from related tables |
| FR-12 | Must | Demonstrate all DBMS laboratory concepts | Each lab concept has a working SQL script and evidence |
| FR-13 | Should | Provide a simple browser interface after database completion | Core workflows can be run through the local web application |
| FR-14 | Could | Add application login and separate staff permissions | Deferred unless time and course requirements permit |

### 1.7 Key user workflows

#### Workflow A - student admission and enrollment

1. Operator records the guardian.
2. Operator creates the student and links the student to the guardian.
3. Operator selects an active batch.
4. System validates that the batch has capacity and that the student is not already enrolled in that batch.
5. The system records the start date and agreed monthly fee. Active enrollment has an open end.
6. The last eligible date is inclusive. A completed or withdrawn enrollment needs its verified end date. Historical reports retain eligible events through that day.

#### Workflow B - class and attendance

1. Operator creates a class-session record for a batch.
2. Operator opens the session attendance list.
3. The system lists enrollments in the batch whose inclusive date range covers the session, including students who later withdrew or completed the course.
4. Operator records Present, Absent, Late or Excused for each student.
5. System rejects duplicate attendance or attendance for an enrollment from a different batch.

#### Workflow C - monthly fee and payment

1. The operator selects a month that overlaps the enrollment by at least one day. The full agreed fee applies, including zero, without proration.
2. Invoice amount is based on the agreed monthly fee at the time the invoice is generated.
3. Operator records a payment against the invoice.
4. One invoice may receive several partial payments.
5. Outstanding balance and payment status are calculated from the invoice amount and payment history; they are not stored as manually editable fields.

#### Workflow D - examination and result

1. Operator creates an exam for a batch.
2. The operator records marks for students eligible in that batch on the exam date.
3. System checks that the enrollment belongs to the exam's batch.
4. System checks that marks are not negative and do not exceed the exam's total marks.
5. Reports show student results and batch performance.

### 1.8 Non-functional requirements

| Area | Requirement |
|---|---|
| Data integrity | Use primary keys, foreign keys, unique constraints, check constraints and transactions wherever suitable |
| Security | Keep database credentials on the backend; use environment variables; parameterize SQL; do not expose SQL Server directly to the browser |
| Reliability | Payment and enrollment operations that involve multiple steps must use transactions |
| Usability | Forms and tables should be understandable to a non-technical coaching-center operator |
| Maintainability | Keep SQL scripts, backend routes and frontend assets organized and named consistently |
| Performance | The MVP should respond comfortably for a small center and a few hundred sample records; avoid premature optimization |
| Portability | Document the SQL Server instance and ODBC driver prerequisites; keep configuration outside source code |
| Testability | Every important business rule must have a positive and negative test case |
| Explainability | The student developer must be able to explain the ERD, keys, relationships, queries, triggers and transactions |

### 1.9 Product success criteria

The MVP is successful when:

- All 12 core tables can be created from clean SQL scripts.
- Relationships, keys and constraints reject invalid references and duplicate records.
- Student enrollment, attendance, invoice, payment and examination workflows work with sample data.
- Partial payments are represented as separate payment records and outstanding balances are calculated correctly.
- The DBMS laboratory concepts are demonstrated through understandable SQL examples.
- Reports produce correct results for the seeded sample data.
- The project can be recreated on the target machine by following the README.
- The project owner can demonstrate the database without depending on generated code that they cannot explain.

## 2. Technical Requirements Document (TRD)

### 2.1 Technical architecture overview

Use a simple three-tier architecture:

1. **Presentation tier:** browser page built with HTML5, CSS3 and Vanilla JavaScript.
2. **Application tier:** Python Flask application exposing HTTP endpoints and validating requests.
3. **Data tier:** Microsoft SQL Server database named `ClassLedgerDB`.

The responsive dashboard supports light and dark themes. It summarizes students, active batches, attendance marks for the Dhaka calendar day and payments for the calendar month. The monthly fee status reflects issued invoices for each batch. The optional manual syllabus percentage is a browser-local display preference. The shared database has no syllabus column. See the [dashboard definitions](../README.md#using-the-dashboard).

Flask serves the HTML page, static CSS and JavaScript files and the API. Keeping the frontend and API on the same local origin avoids unnecessary CORS configuration for the MVP.

![ClassLedger high-level architecture](diagrams/preview/architecture.png)

### 2.2 Application block / request flow

![ClassLedger application block flow](diagrams/preview/block_flow.png)

**Request example:** JavaScript submits a student form using `fetch()`. Flask receives JSON, validates it, executes parameterized T-SQL through pyodbc, and returns a JSON response. JavaScript displays the result. The frontend never connects directly to SQL Server.

### 2.3 Required and recommended technology stack

| Layer / purpose | Technology | Status | Reason |
|---|---|---|---|
| Database engine | Microsoft SQL Server | Required | Central relational database and T-SQL implementation |
| Database client | SQL Server Management Studio (SSMS) | Required | Create database objects, run queries and inspect results |
| Database language | T-SQL | Required | DDL, DML, DQL, DCL, TCL and procedural SQL tasks |
| Frontend structure | HTML5 | Implemented | Semantic page structure and forms |
| Frontend styling | CSS3 | Implemented | Layout, tables, forms and responsive behavior |
| Frontend behavior | Vanilla JavaScript | Implemented | Form events, `fetch()` calls and UI updates |
| Backend framework | Python Flask | Implemented | Lightweight web server and JSON API |
| Database driver | pyodbc | Implemented | Python connection to SQL Server through Microsoft's ODBC driver |
| Database driver dependency | Microsoft ODBC Driver for SQL Server | Implemented | Required by pyodbc to communicate with SQL Server |
| Code editor | Visual Studio Code | Recommended | SQL, Python, HTML, CSS and JavaScript editing |
| Diagram tool | diagrams.net / draw.io | Recommended | ERD, architecture and block diagrams |
| Version control | Git and GitHub | Recommended | Track project changes and maintain a recoverable history |
| API testing | Postman or VS Code Thunder Client | Optional | Test Flask endpoints before connecting the UI |
| Python tests | pytest | Optional | Repeatable backend tests after the API phase |

**Do not add Phaser.** Phaser is a browser game framework and does not help with administrative forms, data tables or reports.  
**Do not add Java Swing.** The selected interface direction is a browser-based application.  
**Do not add an ORM initially.** Use pyodbc with parameterized T-SQL so the database work remains visible and easy to map to the DBMS syllabus.

### 2.4 Runtime and local deployment model

- SQL Server runs as a local database service on the development machine or lab machine.
- Flask runs locally during development.
- The browser opens the local Flask application.
- Flask serves the frontend assets and `/api/...` endpoints.
- Flask connects to SQL Server using pyodbc and a backend-only connection string.
- SSMS is used by the developer to create, inspect and test database objects; SSMS is not part of the end-user runtime path.

The first release is a local academic demonstration. Do not expose it publicly or deploy it to the internet without implementing authentication, authorization, secure configuration, HTTPS and appropriate operational safeguards.

### 2.5 Source layout and installation

| Path | Responsibility |
|---|---|
| `database/00_database.sql`, `01_tables.sql`, `02_seed.sql` | Fresh database, tables with constraints, seed data |
| `database/migrations/001_add_enrollment_end_date.sql` | Upgrade existing enrollments using verified dates |
| `database/03_views.sql`, `04_integrity.sql`, `05_workflows.sql` | Shared views, triggers and stored procedures |
| `database/06_labs.sql` | Twelve academic demonstrations |
| `backend/app.py`, `backend/model.py` | Flask routes, database access, validation and read queries |
| `web/index.html`, `web/style.css`, `web/app.js`, `web/dashboard.js`, `web/assets/` | Operator interface, themes and local assets |
| `tests/` | Schema checks and migration fixtures |
| `docs/diagrams/` | Mermaid sources and rendered diagrams |

Use the [README](../README.md) for exact order. The two setup paths converge before installing views. Migration 001 adds a nullable date, validates event and invoice history, and ensures a trusted status/date check in a single transaction. A failed run rolls back. Human verification of missing end dates takes place between runs.

### 2.6 Database name and table inventory

Database name: **`ClassLedgerDB`**  
Core table count: **12**

| # | Table | Responsibility |
|---:|---|---|
| 1 | Guardians | Parent/guardian contact information |
| 2 | Students | Student profile and guardian reference |
| 3 | Teachers | Teacher profile |
| 4 | Subjects | Master list of subjects |
| 5 | Batches | One subject, one teacher, capacity and standard monthly fee |
| 6 | Enrollments | Student, batch, agreed fee, status and inclusive participation dates |
| 7 | ClassSessions | Individual class dates and times for a batch |
| 8 | Attendance | Attendance for an enrollment in a class session |
| 9 | FeeInvoices | Monthly amount due for an enrollment |
| 10 | Payments | One or more payment transactions against an invoice |
| 11 | Exams | Examination created for a batch |
| 12 | Results | Marks for an enrollment in an exam |

### 2.7 Logical ER diagram

![ClassLedger logical ER diagram](diagrams/preview/erd.png)

[Mermaid source](diagrams/source/ERD.mmd) · [Relational schema](Design-and-demo.md#relational-schema)

Each child references exactly one parent per FK. A parent can have zero or more children. Solid lines identify relationships whose FK forms part of the child primary key. Dashed lines represent the other required FKs. A, B and C each denote one composite unique key. See the dictionary for complete type details.

### 2.8 Data dictionary

The 12 tables contain 66 columns. All primary keys are required. Identity keys increment from 1. All monetary columns use `DECIMAL(10,2)` in BDT. Exam marks use `DECIMAL(6,2)`.

#### 1. Guardians

| Column | SQL Server type | Rule |
|---|---|---|
| GuardianID | INT IDENTITY(1,1) | Primary key |
| GuardianName | NVARCHAR(100) | NOT NULL |
| Phone | VARCHAR(20) | NOT NULL |
| Email | NVARCHAR(254) | NULL |
| Address | NVARCHAR(250) | NULL |

#### 2. Students

| Column | SQL Server type | Rule |
|---|---|---|
| StudentID | INT IDENTITY(1,1) | Primary key |
| GuardianID | INT | NOT NULL; FK to Guardians |
| StudentName | NVARCHAR(100) | NOT NULL |
| DateOfBirth | DATE | NULL |
| Phone | VARCHAR(20) | NULL |
| AdmissionDate | DATE | NOT NULL |
| StudentStatus | VARCHAR(15) | NOT NULL; default Active; CHECK: Active, Inactive, Graduated |

#### 3. Teachers

| Column | SQL Server type | Rule |
|---|---|---|
| TeacherID | INT IDENTITY(1,1) | Primary key |
| TeacherName | NVARCHAR(100) | NOT NULL |
| Phone | VARCHAR(20) | NOT NULL |
| Email | NVARCHAR(254) | NULL |
| JoiningDate | DATE | NOT NULL |
| TeacherStatus | VARCHAR(15) | NOT NULL; default Active; CHECK: Active, Inactive |

#### 4. Subjects

| Column | SQL Server type | Rule |
|---|---|---|
| SubjectID | INT IDENTITY(1,1) | Primary key |
| SubjectName | NVARCHAR(60) | NOT NULL; UNIQUE |
| Description | NVARCHAR(200) | NULL |

#### 5. Batches

| Column | SQL Server type | Rule |
|---|---|---|
| BatchID | INT IDENTITY(1,1) | Primary key |
| SubjectID | INT | NOT NULL; FK to Subjects |
| TeacherID | INT | NOT NULL; FK to Teachers |
| BatchName | NVARCHAR(80) | NOT NULL |
| AcademicLevel | NVARCHAR(40) | NOT NULL |
| MonthlyFee | DECIMAL(10,2) | NOT NULL; CHECK >= 0 |
| Capacity | SMALLINT | NOT NULL; CHECK > 0 |
| BatchStatus | VARCHAR(15) | NOT NULL; default Active; CHECK: Active, Inactive, Completed |

Design rule: one batch has one subject and one assigned teacher. A teacher can teach multiple batches, and a subject can be offered in multiple batches. Individual class dates and times are stored in ClassSessions rather than as comma-separated schedule days in Batches.

#### 6. Enrollments

| Column | SQL Server type | Rule |
|---|---|---|
| EnrollmentID | INT IDENTITY(1,1) | Primary key |
| StudentID | INT | NOT NULL; FK to Students |
| BatchID | INT | NOT NULL; FK to Batches |
| EnrollmentDate | DATE | NOT NULL |
| AgreedMonthlyFee | DECIMAL(10,2) | NOT NULL; CHECK >= 0 |
| EnrollmentStatus | VARCHAR(15) | NOT NULL, default Active. Allowed values are Active, Completed and Withdrawn |
| EnrollmentEndDate | DATE | NULL for Active. Completed and Withdrawn require a verified date on or after EnrollmentDate. The last day is inclusive |

`CK_Enrollments_StatusAndDates` enforces the status and end date together. For an event on date D, require matching batch and `EnrollmentDate <= D` and either a NULL end or `D <= EnrollmentEndDate`. For billing, require the start on or before month end and an open end or end on or after month start. Never substitute current status for historical eligibility.

The database enforces `UNIQUE(StudentID, BatchID)`. This simple rule means one student can have only one enrollment record for a particular batch in the initial model. Re-enrollment into the same batch after withdrawal is not supported in the MVP; revisit this only if the requirement changes.

`AgreedMonthlyFee` snapshots the student's agreed fee for that enrollment. It may differ from the batch's standard fee.

#### 7. ClassSessions

| Column | SQL Server type | Rule |
|---|---|---|
| SessionID | INT IDENTITY(1,1) | Primary key |
| BatchID | INT | NOT NULL; FK to Batches |
| SessionDate | DATE | NOT NULL |
| StartTime | TIME(0) | NOT NULL |
| EndTime | TIME(0) | NOT NULL; CHECK EndTime > StartTime |
| Topic | NVARCHAR(150) | NULL |

A session represents one scheduled/held class occurrence. The database enforces `UNIQUE(BatchID, SessionDate, StartTime)` to prevent duplicate session entries.

#### 8. Attendance

| Column | SQL Server type | Rule |
|---|---|---|
| SessionID | INT | NOT NULL; FK to ClassSessions |
| EnrollmentID | INT | NOT NULL; FK to Enrollments |
| AttendanceStatus | VARCHAR(12) | NOT NULL; CHECK: Present, Absent, Late, Excused |
| Remarks | NVARCHAR(200) | NULL |

Primary key: composite `(SessionID, EnrollmentID)`. A student can have only one attendance record per session. Validate that the referenced enrollment's BatchID matches the class session's BatchID; a normal single-column foreign key cannot enforce this cross-table rule by itself.

#### 9. FeeInvoices

| Column | SQL Server type | Rule |
|---|---|---|
| InvoiceID | INT IDENTITY(1,1) | Primary key |
| EnrollmentID | INT | NOT NULL; FK to Enrollments |
| BillingMonth | DATE | NOT NULL; must be the first day of the month |
| AmountDue | DECIMAL(10,2) | NOT NULL; CHECK >= 0 |
| DueDate | DATE | NOT NULL, on or after BillingMonth |

The database enforces `UNIQUE(EnrollmentID, BillingMonth)`. The billing month is stored as a DATE using the first day of the month, for example 2026-12-01 for December 2026. The invoice amount should use the enrollment's agreed monthly fee at invoice creation time.

#### 10. Payments

| Column | SQL Server type | Rule |
|---|---|---|
| PaymentID | INT IDENTITY(1,1) | Primary key |
| InvoiceID | INT | NOT NULL; FK to FeeInvoices |
| AmountPaid | DECIMAL(10,2) | NOT NULL; CHECK > 0 |
| PaymentDate | DATE | NOT NULL |
| PaymentMethod | VARCHAR(20) | NOT NULL; CHECK: Cash, Bank Transfer, Mobile Banking |
| TransactionReference | NVARCHAR(100) | NULL |

An invoice can have multiple payment records. Do not overwrite an earlier payment when a student pays in installments. Calculate paid amount as `SUM(AmountPaid)` and outstanding balance as `AmountDue - SUM(AmountPaid)`.

#### 11. Exams

| Column | SQL Server type | Rule |
|---|---|---|
| ExamID | INT IDENTITY(1,1) | Primary key |
| BatchID | INT | NOT NULL; FK to Batches |
| ExamName | NVARCHAR(100) | NOT NULL |
| ExamDate | DATE | NOT NULL |
| TotalMarks | DECIMAL(6,2) | NOT NULL; CHECK > 0 |

#### 12. Results

| Column | SQL Server type | Rule |
|---|---|---|
| ExamID | INT | NOT NULL; PK/FK to Exams |
| EnrollmentID | INT | NOT NULL; PK/FK to Enrollments |
| MarksObtained | DECIMAL(6,2) | NOT NULL; CHECK >= 0 |
| Remarks | NVARCHAR(200) | NULL |

Primary key: composite `(ExamID, EnrollmentID)`. Validate that the enrollment's BatchID matches the exam's BatchID and that MarksObtained does not exceed the corresponding Exam.TotalMarks. These are cross-table conditions and require controlled logic such as a set-based trigger or a validated database operation.

### 2.9 Relationship and cardinality rules

| Parent | Child | Cardinality | Meaning |
|---|---|---|---|
| Guardians | Students | 1 to 0..N | One guardian may be linked to multiple students; each student has one primary guardian |
| Students | Enrollments | 1 to 0..N | One student may enroll in multiple batches |
| Teachers | Batches | 1 to 0..N | One teacher may teach multiple batches; each batch has one teacher |
| Subjects | Batches | 1 to 0..N | One subject may appear in multiple batches; each batch has one subject |
| Batches | Enrollments | 1 to 0..N | One batch may contain multiple enrollments |
| Batches | ClassSessions | 1 to 0..N | One batch may have multiple class sessions |
| ClassSessions | Attendance | 1 to 0..N | One session has multiple attendance records |
| Enrollments | Attendance | 1 to 0..N | One enrollment receives attendance records across sessions |
| Enrollments | FeeInvoices | 1 to 0..N | One enrollment may have monthly invoices |
| FeeInvoices | Payments | 1 to 0..N | One invoice may receive multiple partial/full payments |
| Batches | Exams | 1 to 0..N | One batch may have multiple examinations |
| Exams | Results | 1 to 0..N | One exam may have multiple student results |
| Enrollments | Results | 1 to 0..N | One enrollment may have results for multiple exams |

The Student-to-Batch relationship is many-to-many and is resolved by the Enrollments table.

### 2.10 Core business rules and database integrity

| ID | Rule | Preferred enforcement |
|---|---|---|
| BR-01 | Every student must reference one existing primary guardian | NOT NULL + foreign key |
| BR-02 | Each batch has exactly one subject and one teacher | NOT NULL foreign keys in Batches |
| BR-03 | Batch capacity must be a positive number | CHECK constraint |
| BR-04 | Active enrollments must not exceed batch capacity | Transactional procedure and defensive triggers |
| BR-05 | A student cannot be enrolled twice in the same batch | UNIQUE(StudentID, BatchID) |
| BR-06 | A class session must have an end time later than its start time | CHECK constraint |
| BR-07 | Attendance can be recorded once per session per enrollment | Composite primary key |
| BR-08 | Attendance enrollment and class session must belong to the same batch | Set-based validation trigger or controlled database operation |
| BR-09 | One invoice per enrollment per billing month | UNIQUE(EnrollmentID, BillingMonth) |
| BR-10 | Payment amounts must be positive | CHECK constraint |
| BR-11 | Total payments must not exceed invoice amount due | Transaction-safe payment operation; defensive validation trigger |
| BR-12 | Each exam belongs to one batch and has positive total marks | FK + CHECK constraints |
| BR-13 | Results can be recorded only for students enrolled in that exam's batch | Set-based validation trigger or controlled database operation |
| BR-14 | Marks cannot exceed exam total marks | Cross-table validation trigger or controlled database operation |
| BR-15 | Status and attendance values must be from approved lists | CHECK constraints |
| BR-16 | Derive balances, attendance percentages and grades | Queries, views and CASE expressions |
| BR-17 | Active rows have an open end. Closed rows require an inclusive end on or after the start | CK_Enrollments_StatusAndDates |
| BR-18 | Sessions and exams must fall inside the enrollment period | Roster queries, views and history triggers |
| BR-19 | Billing month must overlap the enrollment. Charge the agreed fee at issue time | usp_IssueInvoice and historical checks |
| BR-20 | BillingMonth is the first day of a month and DueDate is on or after it | CHECK constraints |

For capacity and payment checks, use transactions and suitable locking in the authoritative operation to avoid race conditions. Triggers should be set-based so they correctly process multi-row `inserted`/`deleted` sets. Do not write row-by-row trigger logic that assumes only one row changes at a time.

### 2.11 Normalization target

Target: **Third Normal Form (3NF)**.

- **1NF:** Each field contains one atomic value. Do not store a comma-separated list of subjects, attendance dates or payments in one cell.
- **2NF:** Every non-key attribute depends on the whole candidate key. For example, AttendanceStatus depends on the complete `(SessionID, EnrollmentID)` key, and MarksObtained depends on `(ExamID, EnrollmentID)`.
- **3NF:** Non-key attributes depend on keys and not on other non-key attributes. Guardian details are stored in Guardians rather than repeated in Students; teacher details are stored in Teachers rather than repeated in Batches; subject names are stored in Subjects rather than repeated in Batches.

Do not store values that can be derived reliably from existing records, such as invoice outstanding balance, total payments, attendance percentage or grade, unless a later requirement justifies a deliberate snapshot.

### 2.12 SQL Server implementation guidance

- Use `IDENTITY(1,1)` for surrogate integer primary keys where listed.
- Name primary keys consistently, for example `PK_Students`.
- Name foreign keys consistently, for example `FK_Students_Guardians`.
- Name check and unique constraints consistently, for example `CK_Payments_AmountPaid` and `UQ_Enrollments_Student_Batch`.
- Use `DECIMAL`, not `FLOAT`, for fees and marks.
- Use `NVARCHAR` for names and human-readable text; use `VARCHAR` for phone/status codes where appropriate.
- Use foreign keys for referential integrity. SQL Server does not automatically create indexes on every foreign-key column; add indexes for common joins and lookups when useful.
- Prefer `SET XACT_ABORT ON` and explicit transactions for multi-step data changes where appropriate.
- Use `TRY...CATCH` with `ROLLBACK` for transaction error handling.
- Use `THROW` for clear validation errors in T-SQL.
- Avoid hard-deleting referenced student, teacher or batch records in normal operation; use status fields to deactivate records.
- Use parameterized SQL in Flask; never concatenate untrusted user input into SQL strings.

### 2.13 Database objects

The application uses four views, eight set-based triggers and three stored procedures. The inventory describes the packaged implementation.

#### Views

| View | Purpose |
|---|---|
| `vw_StudentEnrollmentDetails` | Student, batch, subject and teacher summary |
| `vw_AttendanceSummary` | Attendance counts and percentage per enrollment/batch |
| `vw_InvoiceBalances` | Invoice amount, total paid and outstanding balance |
| `vw_ExamResultDetails` | Student results with exam and batch details |

#### Triggers

| Trigger | Event and responsibility |
|---|---|
| `trg_Attendance_ValidateBatch` | Attendance inserts and updates require the correct batch and an eligible date |
| `trg_Results_ValidateBatchAndMarks` | Result inserts and updates require eligible enrollment and marks within the exam total |
| `trg_Payments_PreventOverpayment` | Payment inserts and updates must stay within each affected invoice total |
| `trg_Batches_CheckCapacity` | Batch updates must accommodate existing active students |
| `trg_Enrollments_CheckHistory` | Enrollment inserts and updates enforce capacity and protect existing attendance, results and invoices |
| `trg_ClassSessions_CheckHistory` | Session updates must preserve recorded attendance eligibility |
| `trg_Exams_CheckHistory` | Exam updates must preserve recorded score eligibility and limits |
| `trg_FeeInvoices_CheckHistory` | Invoice updates preserve the issued charge, month and enrollment |

#### Stored procedures

- `usp_CreateEnrollment` locks the batch and checks student existence, duplicates, batch availability and capacity.
- `usp_IssueInvoice` locks the enrollment, checks month overlap and copies the agreed fee into the invoice.
- `usp_RecordPayment` locks the invoice, checks the proposed total and inserts an installment.

### 2.14 API contract

[Current API and workflows](Design-and-demo.md#api) document the implemented routes. The backend returns enrollment dates as ISO strings and an open end as JSON `null`. Roster eligibility uses the event date. Flask uses parameterized queries and maps database errors to HTTP responses.

### 2.15 Security and configuration requirements

- Provide the connection through the process environment variable `CLASSLEDGER_CONNECTION_STRING`. Use placeholders in documentation and keep credentials outside the repository.
- Never place database usernames/passwords in HTML or JavaScript.
- Use pyodbc parameter placeholders (`?`) for query values.
- Give the application database account only the permissions required by the app.
- Use a separate development/admin account in SSMS for schema changes.
- Do not expose SQL Server directly to the browser or to an untrusted network.
- Do not deploy the MVP publicly while it lacks application authentication and HTTPS.
- For future multi-user support, design application authentication and authorization explicitly rather than assuming SQL Server roles map automatically to browser users.

### 2.16 Error handling and validation

- Validate required values and basic formats in the frontend for usability.
- Repeat all important validation in Flask because clients can bypass browser checks.
- Use SQL constraints for permanent data-integrity rules.
- Catch database exceptions and return safe, understandable messages; do not return connection strings, SQL credentials or stack traces to the browser.
- Roll back transactions on failure.
- Distinguish validation errors, not-found errors, duplicate/conflict errors and unexpected server errors.

### 2.17 Testing strategy

| Test level | What to test | Example |
|---|---|---|
| Schema tests | Keys, data types, nullability, constraints | Insert a student with a nonexistent GuardianID and confirm rejection |
| CRUD tests | Basic record operations | Create, view, update and search a student |
| Relationship tests | Joins and FK behavior | List students with their batches and teachers |
| Business-rule tests | Capacity, attendance, billing and marks | Try to enroll beyond capacity; try to overpay an invoice |
| Transaction tests | Commit and rollback | Force a payment operation to fail and verify no partial transaction remains |
| Report tests | Aggregate calculations | Compare invoice balance and attendance percentage with manually calculated sample values |
| API tests | HTTP status, JSON and validation | Submit a valid and invalid student request |
| UI tests | Basic form and table behavior | Add a student and confirm it appears in the student list |

Every major business rule needs at least one valid test and one invalid test. Keep a small repeatable seed dataset so the same demonstration can be run again.

## 3. DBMS laboratory coverage matrix

The project must demonstrate the following course topics using SQL Server/T-SQL. The examples below are implementation directions; the exact queries will be created and tested in the dedicated SQL phase.

| Lab no. | Experiment | ClassLedger implementation evidence |
|---:|---|---|
| 1 | SQL Server and SSMS installation | Database created and managed in SSMS |
| 2 | DDL | CREATE DATABASE, CREATE TABLE, ALTER TABLE, constraints |
| 3 | DML | INSERT, UPDATE and DELETE on sample records |
| 4 | DQL | SELECT, WHERE, ORDER BY, GROUP BY and HAVING |
| 5 | DCL and TCL | GRANT/REVOKE/DENY or role permissions; BEGIN TRANSACTION, COMMIT and ROLLBACK |
| 6 | Built-in functions | COUNT, SUM, AVG, MIN, MAX, GETDATE, DATEDIFF, COALESCE and CAST/CONVERT where suitable |
| 7 | Set operators | UNION, INTERSECT and EXCEPT for student sets across subjects/batches |
| 8 | JOIN | Combine students, enrollments, batches, subjects, teachers, invoices and payments |
| 9 | Nested queries | Find students above a batch average; find enrollments with unpaid invoices |
| 10 | Views | Create student-enrollment, attendance, invoice-balance and result views |
| 11 | Triggers | Validate attendance batch, result batch/marks and payment overpayment |
| 12 | Control structures | IF for validation, CASE for grade/payment status, WHILE for a controlled demonstration; prefer set-based production logic |

Maintain a separate SQL script or clearly labeled section for each experiment so the instructor can locate evidence quickly. Do not insert artificial loops into normal business operations merely to show that WHILE exists.

## 4. Phased implementation roadmap

The original academic phases below explain the build sequence. Follow the [project instructions](../PROJECT_INSTRUCTIONS.md) for current approvals.

![ClassLedger phased implementation roadmap](diagrams/preview/roadmap.png)

### Phase 0 - Project baseline and environment

**Goal:** Freeze the MVP scope and confirm that the development environment is ready.

Tasks:
- Review this PRD/TRD and confirm the 12-table MVP boundary.
- Confirm SQL Server and SSMS are installed and accessible.
- Create a Git repository and initial README.
- Record local environment details without committing secrets.

Deliverables:
- Approved PRD/TRD.
- Working SQL Server/SSMS connection.
- Empty project repository with README and `.gitignore`.

Exit criteria:
- A test query executes in SSMS.
- Project scope and exclusions are understood.

### Phase 1 - ERD and relational design review

**Goal:** Finalize the database model before writing table-creation scripts.

Tasks:
- Review all 12 entities and their attributes.
- Confirm every PK, FK, UNIQUE and CHECK rule.
- Review 1:N and M:N relationships and composite keys.
- Confirm 1NF, 2NF and 3NF reasoning.
- Resolve any remaining design concerns before schema creation.

Deliverables:
- Final ER diagram.
- Relational schema/data dictionary.
- Business-rule list.

Exit criteria:
- No unexplained relationship or attribute remains.
- ERD and data dictionary agree.
- Project owner can explain why each table exists.

### Phase 2 - SQL Server database construction

**Goal:** Build a clean and reproducible relational database.

Tasks:
- Create `ClassLedgerDB`.
- Create tables in dependency order.
- Add primary keys, foreign keys, unique constraints and check constraints.
- Add essential indexes only where justified.
- Insert realistic but fictional sample data.
- Verify table relationships and invalid-data rejection.

Deliverables:
- `00_database.sql`, `01_tables.sql` and `02_seed.sql`.
- Migration 001 for existing installations.
- SSMS screenshots or test output.

Exit criteria:
- Database can be built from scripts on a clean instance.
- All 12 tables exist.
- Constraints reject invalid data.
- Seed data supports joins and reports.

### Phase 3 - DBMS laboratory SQL implementation

**Goal:** Demonstrate all 12 laboratory topics using ClassLedger.

Tasks:
- Implement DDL, DML and DQL examples.
- Implement DCL and transaction examples.
- Create built-in function, set operator, JOIN and nested query examples.
- Create views and set-based triggers.
- Demonstrate IF, CASE and WHILE.
- Test positive and negative cases.

Deliverables:
- `03_views.sql`, `04_integrity.sql`, `05_workflows.sql` and `06_labs.sql`.
- Query output evidence and brief explanations.

Exit criteria:
- Every lab topic has a working example.
- The owner can explain the purpose and output of each query.
- Important business rules have repeatable tests.

### Phase 4 - Flask backend and SQL Server connectivity

**Goal:** Add a small API without changing a stable database design unnecessarily.

Tasks:
- Set up a Python virtual environment and requirements file.
- Install Flask, pyodbc and the required Microsoft ODBC driver.
- Configure database access through environment variables.
- Implement a database connection helper.
- Add a health endpoint and one read-only endpoint first.
- Add CRUD and workflow endpoints incrementally.
- Use parameterized queries, validation and transactions.

Deliverables:
- Flask application.
- Working pyodbc connection.
- Documented API endpoints.
- API tests for valid and invalid requests.

Exit criteria:
- Flask can read from and write to SQL Server.
- Credentials are not committed or exposed to the browser.
- API validation and error handling work.

### Phase 5 - HTML/CSS/Vanilla JavaScript frontend

**Goal:** Build a simple operator interface on top of the stable API.

Tasks:
- Create the page layout and navigation.
- Build student/guardian and teacher forms.
- Build subject/batch and enrollment screens.
- Build class-session and attendance screens.
- Build invoice/payment screens.
- Build exam/result and report screens.
- Use JavaScript `fetch()` to call Flask endpoints.

Deliverables:
- `index.html` (or Flask template).
- CSS stylesheet.
- JavaScript modules for page behavior.
- Working forms and data tables.

Exit criteria:
- Main workflows can be completed through the browser.
- Loading, success, empty and error states are handled.
- The frontend contains no database credentials or direct SQL access.

### Phase 6 - Integration, testing and refinement

**Goal:** Verify the end-to-end application and correct defects.

Tasks:
- Run complete student-to-enrollment workflow.
- Run class-session and attendance workflow.
- Run invoice, partial-payment and balance workflow.
- Run examination and results workflow.
- Test invalid values, duplicate records and failed transactions.
- Check layout and usability at the target screen size.
- Fix defects without changing scope unnecessarily.

Deliverables:
- Test-case sheet and results.
- Corrected SQL and application code.
- Final screenshots.

Exit criteria:
- All MVP acceptance criteria pass.
- No known critical data-integrity defect remains.

### Phase 7 - Documentation and semester demonstration

**Goal:** Package the project so it can be reviewed, recreated and explained.

Tasks:
- Complete project report and README.
- Include problem statement, objectives, scope and tech stack.
- Include ERD, architecture and relational schema.
- Include selected SQL scripts and query explanations.
- Include screenshots and test results.
- Prepare a short demo sequence and explain the DBMS concepts.

Deliverables:
- Final source repository.
- Project report.
- SQL scripts and setup instructions.
- Demonstration slides or notes, if required by the instructor.

Exit criteria:
- A reviewer can follow the README to recreate the database.
- The student can explain the design and demonstrate the main workflows.

## 5. Project instructions

Use [PROJECT_INSTRUCTIONS.md](../PROJECT_INSTRUCTIONS.md) as the single development and review protocol.

## 6. Risks, limitations and deferred decisions

| Risk / decision | Mitigation |
|---|---|
| Scope creep | Keep the out-of-scope list fixed during the MVP |
| Database design changes after coding starts | Review and freeze ERD/data dictionary before Phase 2 |
| Trigger complexity | Use set-based triggers; put multi-step workflows in transactions/procedures |
| Payment overpayment under concurrent requests | Serialize the payment operation with transaction/locking; use a trigger as a defensive rule, not the only concurrency strategy |
| Cross-batch attendance/results | Validate session/exam batch against enrollment batch |
| Secrets accidentally committed | Keep credentials outside Git and restrict local environment access |
| Weak application access control | Keep MVP local-only; implement authentication before any public deployment |
| Overengineering frontend | Use plain HTML, CSS and Vanilla JavaScript; do not add Phaser or a frontend framework for the MVP |
| Confusion between backend and DBMS logic | Keep relational integrity, reporting queries and lab demonstrations in SQL Server wherever appropriate |

### Deferred decisions

- Exact SQL Server edition and instance name depend on the user's installed environment.
- The tested setup uses Python 3.12. See `requirements.txt` for the pinned Flask and pyodbc versions.
- Application authentication is deferred and must be revisited before any deployment beyond localhost.
- The requirement for a GUI depends on the instructor's submission expectations; database-first implementation remains mandatory.
- Any additional table or feature requires a documented scope change.

## 7. Final project principle

**ClassLedger is a DBMS project first and a web application second.** The database model, data integrity, SQL queries, transactions, views and triggers are the core academic deliverables. The Flask API and browser interface are supporting layers added after the database is stable.

Build, test, understand and document each phase before moving to the next.
