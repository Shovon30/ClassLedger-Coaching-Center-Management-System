[README.md](https://github.com/user-attachments/files/36264674/README.md)
# ClassLedger-Coaching-Center-Management-System
ClassLedger is a web-based coaching center management system for managing students, teachers, batches, attendance, fees, examinations, and reports. Built with Flask, Microsoft SQL Server, and Vanilla JavaScript, it demonstrates practical DBMS concepts through a 3NF-normalized database a# ClassLedger · Coaching Center Management S# ClassLedger · Coaching Center Management System

ClassLedger helps a small coaching center in Bangladesh manage students, class schedules, attendance, tuition and exam results. A staff member can open a class register, see who was eligible on that date, record attendance and follow the same enrollment through to its invoices and results.

This is a **DBMS semester project** built with **SQL Server, Flask, pyodbc and vanilla JavaScript**. It connects 12 laboratory experiments to a working application for a single local operator.

Deployment link - https://classledger-five.vercel.app/

[Tour](#try-the-demo) · [Install](#installation) · [Architecture](#system-architecture) · [ERD](#entity-relationship-diagram) · [SQL rules](#database-logic) · [API](#flask-api) · [UI](#using-the-dashboard) · [12 labs](#dbms-laboratory-guide) · [Tests](#verification-and-troubleshooting) · [Viva](#presentation-and-viva)

[![ClassLedger dashboard showing the daily schedule, four summary cards, batch occupancy, syllabus progress and fee status](docs/Overview.png)](docs/Overview.png)

[Dark dashboard](docs/ui/dashboard-dark.png) · [Mobile layout](docs/ui/mobile.png) · [Liquid Glass walkthrough · 29 seconds](docs/ui/glass-motion.mp4) · [Full database diagram](docs/diagrams/preview/erd.png)

## How to use this guide

| If you are here to… | Start with | Finish with |
|---|---|---|
| See the product without installing anything | [Offline tour](#try-the-demo) | [Screen guide](#using-the-dashboard) and [motion video](docs/ui/glass-motion.mp4) |
| Run a new copy on Windows | [Fresh installation](#fresh-database) | [Start Flask](#start-flask-on-windows) and [verify the seed](#reconcile-the-seed-in-ssms) |
| Bring an older database forward | [Backup and upgrade](#existing-database-upgrade) | [Post-installation checks](#post-installation-checks) |
| Review the design | [Requirements](#requirements-and-business-rules) and [request flow](#how-a-register-reaches-the-database) | [ERD](#entity-relationship-diagram), [66 fields](#data-dictionary) and [3NF](#why-the-design-targets-third-normal-form) |
| Work on Flask or the UI | [Request and response contracts](#request-and-response-reference) | [Full practice scenario](#practice-scenario) and [client behavior](#client-behavior) |
| Prepare a lab book or project defense | [All twelve labs](#dbms-laboratory-guide) and [worked reports](#worked-reports) | [Evidence record](#what-was-verified) and [viva guide](#presentation-and-viva) |
| Maintain the project | [Project history](#development-history) and [known limits](#current-limits) | [Correction roadmap](#correction-roadmap) and [source map](#repository-guide) |

**Follow one real-world decision.** Chen Wei withdrew from Math A on 20 September. Should he appear in that day's quiz, the next day's register, the September bill or the October bill? The answers are **yes, no, yes, no**. His Physics A work is unaffected. Every answer follows from a separate agreement between a student and a batch.

> **Before you run anything** — The offline demo is read-only. The Flask edition writes to the SQL Server instance you configure. Use fictional data and a separate practice instance for write examples. Never reseed a database that holds your work.

## Try the demo

Download the complete project ZIP or use **Code → Download ZIP** on GitHub. Extract the archive and double-click [Preview.html](Preview.html). Open the downloaded file in a browser. GitHub's file viewer displays the HTML source.

| Mode | How to open it | Where the records come from | Can it save records? |
|---|---|---|---|
| Offline preview | Double-click `Preview.html` | An embedded snapshot of 52 fictional records and the corresponding API results | No. You can navigate, search and inspect forms. |
| Local application | Start Flask and open `http://127.0.0.1:5000/` | Your SQL Server database, `ClassLedgerDB` | Yes. Each successful write updates the database. |

### A five-minute tour

1. **Students** — Search for `Shah`. Asha and Diya have different student records and share one guardian.
2. **Batches & Schedules** — Compare Math A, Math B and Physics A. Their active seat counts are **3/3**, **0/4** and **2/4**.
3. **Attendance** — Open the Math A register for 21 September 2026. Diya is unmarked. Chen's Math A enrollment ended the previous day, so his name is absent from this roster.
4. **Fee Management** — Filter invoices by `2026-09`. Compare Asha's settled Math A charge, Bilal's partial payment and Diya's zero-fee invoice.
5. **Exams & Results** — Open **Exam results**. Bilal has a recorded zero in Algebra. Chen has a pending Mechanics score. The distinction matters when computing an average.

All figures in this tour refer to the original seed. Local edits change the results. The [dashboard guide](#using-the-dashboard) explains why the live app can show a different day or month.

## Development history

The project began with a product requirements document (PRD), a technical requirements document (TRD), an ER diagram, an application flow and a [development roadmap](docs/diagrams/preview/roadmap.png). The sequence below records how those plans became the current package. The original academic phases and the later audit groups use separate numbering.

| Milestone | What changed | Evidence and boundary |
|---|---|---|
| Phases 0 and 1 · requirements and design | Agreed on a small, single-center system, the 12-table model, normalization targets, billing rules and a data dictionary. | [Planning baseline](docs/Planning-baseline.md) and [relational schema](docs/Design-and-demo.md#relational-schema) |
| Phase 2 — database | Created `ClassLedgerDB`, then its tables in dependency order, then the fictional data. | The original SSMS run confirmed ONLINE, 12 tables, constraint counts, 52 rows and the billing totals. |
| Phase 3 — laboratory work | Demonstrated the 12 experiments, including four views, set-based validation and explicit transactions. | The original lab run recorded evidence for each lab. The [lab guide](#dbms-laboratory-guide) gives the repeatable queries and checkpoints. |
| Phase 4 — connection and records | Verified Flask connectivity, search, student creation, teacher and batch listings, enrollments, sessions and attendance. | The local milestones below document the observed HTTP outcomes. Later integrated tests cover the remaining workflows. |
| Phases 5 and 6 · frontend and integration | Connected the browser to the Flask API and SQL Server. Added a self-contained snapshot for demonstration without a running database. | [Preview.html](Preview.html) is suitable for navigation and inspection. Use the live application for persistence evidence. |
| Phase 7 · documentation and demonstration | Prepared the relational schema, illustrated guide, lab checks and presentation sequence. | [Presentation and viva](#presentation-and-viva) provides a rehearsal plan. Academic assessment takes place separately. |
| Schema audit, Group 1 | Reconciled `EnrollmentEndDate` across the dictionary, schema and ERD. Added a guarded upgrade for earlier installations and consolidated [project instructions](PROJECT_INSTRUCTIONS.md). | The [migration record](docs/Verification.md) includes repeat runs, historical conflicts, rollback and a restore rehearsal. |
| Interface revisions | Added glass navigation, then the academic teal-to-indigo dashboard, responsive workspaces and themes. Added optional pointer reflections, a moving drop, control highlights and click feedback across pages. | [Latest UI](#liquid-glass-and-accessibility) and [motion walkthrough](docs/ui/glass-motion.mp4). The visual changes leave the 12-table schema intact. |

<details>
<summary><strong>Original Windows and SSMS acceptance log</strong> · Why a developer's database can differ from the demo</summary>

These results were reported during the staged local build. They describe one evolving database. The [reproduction run](#what-was-verified) starts independently from an untouched seed.

| Operation in development order | Observed outcome |
|---|---|
| `GET /api/health` | 200 for `ClassLedgerDB` |
| `GET /api/students` and name search | Four original students and working search |
| `POST /api/students` with an existing guardian | 201 for a valid record, 400 for a blank name. Count changed from four to five and the added record matched SSMS. |
| `GET /api/teachers` | 200. Both teacher records matched SSMS. |
| `GET /api/batches` before adding a membership | 200. Active counts were 3, 0 and 2 for Math A, Math B and Physics A. |
| `POST /api/enrollments` | Duplicate and full batch each returned 409. The Math B membership returned 201. |
| `POST /api/sessions` | Valid 201, duplicate 409, invalid time range 400 |
| `POST /api/sessions/{id}/attendance` | Valid 201, duplicate 409, wrong batch 422 with rollback |

A fifth student or a nonempty Math B after this test is consistent with the successful writes. Compare an upgraded database with its own saved counts. Reserve the 52-row checks for an untouched installation.

</details>

### Requirements and business rules

The operator is a teacher, administrator or assistant using one trusted local workspace. A student or guardian is a person in the database. No student or guardian login is required. The IDs below refer to the [PRD and TRD](docs/Planning-baseline.md). They also identify where to look when a requirement fails.

| Requirement | Business rules | Implementation and practical acceptance check |
|---|---|---|
| FR-01, FR-02 · guardians and students | BR-01, BR-15 | `Students.GuardianID` must reference a guardian. Search Shah and follow both students to Meera. A missing guardian must fail. |
| FR-03, FR-04 · staffing and batches | BR-02, BR-03, BR-15 | Teacher and subject foreign keys are mandatory. Open the two Math batches and compare teacher, capacity and fee. Zero capacity must fail. |
| FR-05 · enrollment | BR-04, BR-05, BR-17 | The procedure checks seats and duplicate membership. The period constraint distinguishes an open enrollment from a closed one. Review the outstanding admission checks under [limits](#current-limits). |
| FR-06, FR-07 · sessions and attendance | BR-06–08, BR-15, BR-18 | End must follow start. For each eligible session and enrollment there can be at most one mark. Try a duplicate and a mixed-batch request. |
| FR-08, FR-09 · tuition | BR-09–11, BR-19, BR-20 | One issued charge per eligible enrollment and month. Follow two installments into a single invoice total. Try paying above the remaining balance. |
| FR-10 · exams | BR-12–14, BR-18 | A score requires the right batch, date and maximum. Distinguish zero from an unrecorded score. |
| FR-11 · reports | BR-16 | Views derive attendance, balances and exam percentages. The current interface reports percentages and recording status. The baseline's possible letter grade has no implemented grading scale. |
| FR-12 · laboratory evidence | Across the schema | Run the exercises and retain query text, results, errors and post-test counts. |
| FR-13 · browser UI | Across the workflows | Follow a record from a form to its API response, the matching SQL row and the refreshed report. |
| FR-14 · separate staff login | Deferred | The Admin control manages display preferences. SQL Server permissions and the Lab 5 reader demonstration do not provide web authentication. |

**Why this stack fits the project.** SQL Server keeps constraints, joins, views, T-SQL procedures and triggers visible in SSMS. Flask exposes a small HTTP API. pyodbc binds values and carries transactions through Microsoft's ODBC driver. HTML, CSS and JavaScript run in the browser without a build step. This separation lets an examiner inspect a SQL rule independently and then see it applied to a real form.

## Installation

### Requirements

| Component | Version or role |
|---|---|
| Microsoft SQL Server | SQL Server 2022 Developer was used for the recorded database tests. The scripts use T-SQL, including `CREATE OR ALTER`. |
| SQL Server Management Studio (SSMS) | Run setup scripts, inspect tables and capture laboratory evidence. |
| Python | 3.12 is the documented setup. The commands below use the Windows Python launcher. |
| Microsoft ODBC Driver 18 for SQL Server | Install the system driver separately. The Python package uses it to connect to SQL Server. |
| Flask and pyodbc | `Flask==3.1.2` and `pyodbc==5.2.0` are pinned in [requirements.txt](requirements.txt). |
| Browser and editor | Use a modern browser. VS Code is convenient for editing. The web interface needs no Node.js build or external CDN. |

Start the SQL Server service and connect through SSMS. Note the **server and instance name** you used. Open the extracted folder that contains `README.md`, `backend/` and `database/`.

**Choose one database path.** A fresh installation creates a classroom dataset. An upgrade keeps your own records. If the current schema and database objects are already installed and you only need the Liquid Glass interface, back up your project folder, replace `web/` and `Preview.html` together, and hard-refresh the browser. The visual update needs no SQL changes.

### Fresh database

Use an instance where `ClassLedgerDB` does not yet exist. In SSMS open and execute each **whole file** in order. Check **Messages** after each file and stop on errors. After step 1, confirm the database is online.

| Order | File | What it creates |
|---|---|---|
| 1 | [00_database.sql](database/00_database.sql) | `ClassLedgerDB` |
| 2 | [01_tables.sql](database/01_tables.sql) | 12 tables, keys, defaults and constraints, including `EnrollmentEndDate` |
| 3 | [02_seed.sql](database/02_seed.sql) | 52 fictional rows for the demo and labs. Run once against empty tables. |
| 4 | [03_views.sql](database/03_views.sql) | Four reporting views |
| 5 | [04_integrity.sql](database/04_integrity.sql) | Eight set-based triggers |
| 6 | [05_workflows.sql](database/05_workflows.sql) | Enrollment, invoice and payment procedures |

Select **ClassLedgerDB** and run [00_record_counts.sql](tests/sql/00_record_counts.sql) followed by [01_schema_checks.sql](tests/sql/01_schema_checks.sql). Compare with the [expected results](#verification-and-troubleshooting).

The fresh schema includes migration 001. The separate [laboratory script](database/06_labs.sql) is for practice after setup. It is unnecessary for starting the app.

### Existing database upgrade

**Skip scripts 00, 01 and 02.** On a compatible earlier installation, run migration 001 **before** scripts 03–05. Those files depend on `EnrollmentEndDate`. Open the instructions below before making changes.

<details>
<summary><strong>Backup, migration, reconciliation and recovery in SSMS</strong></summary>

Migration 001 handles the enrollment end date in the existing 12-table design. Compare any other local schema changes with [01_tables.sql](database/01_tables.sql) first.

1. Stop Flask and pause all writes. Confirm the server and database. Right-click **ClassLedgerDB → Tasks → Back Up**. Choose a **Full**, **Copy-only** backup to a new file. Enable checksum and backup verification. Confirm the SQL Server service can write to the destination.
2. Use **Restore Database → Device** to rehearse recovery on a separate instance. Restore under the name `ClassLedgerDB` on that isolated instance. Check the destination and file paths before proceeding. Rehearse the following upgrade there first.
3. In a fresh SSMS query window select `ClassLedgerDB`. Run [00_record_counts.sql](tests/sql/00_record_counts.sql). Save the original counts, enrollment fields, IDs and financial totals privately.
4. Run [001_add_enrollment_end_date.sql](database/migrations/001_add_enrollment_end_date.sql) as one batch with implicit transactions off and no open transaction. Leave the verified input block empty on the first run. The migration checks for the column before adding it and takes an exclusive enrollment lock while validating history.
5. Continue only after **Migration 001 complete**. On failure, the migration rolls back its schema, date and constraint changes together. Use the result grid and the table below to investigate.
6. Run [03_views.sql](database/03_views.sql), [04_integrity.sql](database/04_integrity.sql) and [05_workflows.sql](database/05_workflows.sql) in that order. Check each file separately.
7. Repeat [00_record_counts.sql](tests/sql/00_record_counts.sql). Compare with **your saved baseline**. Original values and totals must match. `EndDateBytes` should be 3. Run [01_schema_checks.sql](tests/sql/01_schema_checks.sql). Confirm the status/date constraint has `is_disabled = 0` and `is_not_trusted = 0`. Review any extra custom checks.
8. Repeat the migration with empty input. Expect `ColumnAdded = 0` and `VerifiedDatesApplied = 0`. Confirm the dates below before restarting Flask. Retain the backup until you finish verification.

```sql
SELECT EnrollmentID, StudentID, BatchID, EnrollmentDate,
       EnrollmentStatus, EnrollmentEndDate
FROM dbo.Enrollments
ORDER BY EnrollmentID;
```

| SQL error | What to check |
|---|---|
| 51301 or 51302 | Table inventory, permissions, column types and nullability |
| 51303 | Confirm that the enrollment, student, batch and any existing date match the source record. |
| 51304 | Review the reported enrollment and any conflict with attendance, results or billing history. |
| 51305 | Compare the existing named status/date constraint with the packaged definition. |

For a missing end date, make a **private copy** of the migration. Between the verified input markers supply one row for each affected enrollment, using IDs and dates confirmed from original records. This example applies **only to the disposable closed-enrollment test fixture**.

```sql
INSERT @VerifiedDates (EnrollmentID, StudentID, BatchID, EndDate)
VALUES (2, 2, 1, '20260920'), (3, 3, 1, '20260919');
```

Rerun the entire private copy. Never infer an end date from a student's last class or invoice. If the evidence is missing, leave the upgrade pending. If a later installation script fails, keep writes paused. Resolve the failure or restore the verified backup to an isolated instance and compare its data before arranging recovery. Keep private scripts, backups and result grids out of Git.

</details>

### Start Flask on Windows

Open PowerShell at the repository root. Replace `YOUR_SERVER_INSTANCE` with the instance name that worked in SSMS. For a local named instance it may look like `localhost\SQLEXPRESS`.

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt

$env:CLASSLEDGER_CONNECTION_STRING = 'DRIVER={ODBC Driver 18 for SQL Server};SERVER=YOUR_SERVER_INSTANCE;DATABASE=ClassLedgerDB;Trusted_Connection=yes;Encrypt=yes;TrustServerCertificate=no;'

.\.venv\Scripts\python.exe -m flask --app backend.app run --host 127.0.0.1 --port 5000
```

Keep this terminal open. Open [the health endpoint](http://127.0.0.1:5000/api/health) and expect HTTP 200 with the following values.

```json
{
  "database": "ClassLedgerDB",
  "status": "ok"
}
```

Now open [the dashboard](http://127.0.0.1:5000/). The health endpoint verifies the connection and database name. The SSMS checks verify the schema. Press **Ctrl+C** in the server terminal to stop Flask.

- Set the environment variable again when starting a new PowerShell session. You can reuse the virtual environment.
- The example uses Windows authentication. For SQL authentication, replace `Trusted_Connection=yes` with private `UID` and `PWD` settings. Keep credentials outside the repository.
- Use a trusted server certificate. A known local development instance with a self-signed certificate can use `TrustServerCertificate=yes` for testing. This bypasses server certificate validation.
- Use separate setup and runtime permissions. The app is designed for a trusted local operator. Keep Flask bound to loopback.

### Post-installation checks

In SSMS, select the same instance you configured in PowerShell. The server connection in Object Explorer and the active query window can point at different instances. Run this read-only check in the query window.

```sql
USE ClassLedgerDB;
GO
SELECT SERVERPROPERTY('ServerName') AS ConnectedInstance,
       DB_NAME() AS CurrentDatabase,
       DATABASEPROPERTYEX(DB_NAME(), 'Status') AS DatabaseStatus,
       COL_LENGTH('dbo.Enrollments', 'EnrollmentEndDate') AS EndDateBytes;

SELECT COUNT(*) AS Enrollments,
       SUM(CASE WHEN EnrollmentStatus = 'Active' THEN 1 ELSE 0 END) AS ActiveSeats,
       COUNT(EnrollmentEndDate) AS ClosedPeriods
FROM dbo.Enrollments;
```

Expect `ClassLedgerDB`, `ONLINE` and **3** bytes for the nullable SQL Server `DATE` column. On the original seed expect **6 enrollments, 5 active seats and 1 closed period**. A null column length can mean the column is missing or the caller lacks metadata visibility.

In a second PowerShell window at the repository root, verify the driver and exercise the read path before opening a form.

```powershell
.\.venv\Scripts\python.exe -c "import pyodbc; print(pyodbc.drivers())"
$base = 'http://127.0.0.1:5000/api'
Invoke-RestMethod "$base/health"
(Invoke-RestMethod "$base/batches").batches |
    Select-Object batch_name, active_enrollments, capacity, monthly_fee
(Invoke-RestMethod "$base/reports/outstanding-fees").outstanding_fees |
    Measure-Object -Property balance -Sum
```

The ODBC list should contain `ODBC Driver 18 for SQL Server`. On a fresh database the three batches have **11 seats in total**. Six invoices have an outstanding balance totaling **৳4,500.00**. If the database is already in use, compare against the totals in SSMS.

<details>
<summary><strong>What the environment setting controls</strong></summary>

| Setting | How to choose it |
|---|---|
| `DRIVER` | Match the name reported by pyodbc. Installing the Python package alone does not install the native driver. |
| `SERVER` | Use the same server name and instance as SSMS. A named instance can use `localhost\SQLEXPRESS`. A TCP endpoint can use `tcp:localhost,1433` if that is its configured port. |
| `DATABASE` | Select `ClassLedgerDB` explicitly. The backend checks `DB_NAME()` before it runs the request. |
| Authentication | Windows authentication uses the identity running Flask. SQL authentication requires a private SQL login and password. The user logged into SSMS might be different. |
| Transport | `Encrypt=yes` requests an encrypted connection. With `TrustServerCertificate=no` the certificate and server name must validate. |
| Scope | Flask reads `CLASSLEDGER_CONNECTION_STRING` from the process environment. Restart the process after changing it. The front end needs no database settings. |

SQL Server runs the database engine. SSMS is a client, so closing SSMS leaves the engine running. Closing Flask stops the local web application. A repository ZIP contains the scripts and fictional sample data, **never a backup of records you entered**. Keep database backups and any exported student information outside the repository.

The installation and permission lab need broader rights than day-to-day work. For a dedicated local runtime identity, grant only the reads, master-record inserts and updates, session and exam inserts, register inserts and procedure execution used by the routes. Verify with that identity. Keep rights to create users, alter schema or run migrations with a separate operator.

</details>

## System architecture

ClassLedger uses three tiers. The browser presents records, Flask coordinates requests, and SQL Server stores facts and enforces relational rules. Flask serves the page, assets and JSON API from the same origin.

```mermaid
flowchart TB
    UI["Browser · HTML5, CSS3 and vanilla JavaScript"]
    API["Flask · backend/app.py"]
    Rules["backend/model.py · allowed fields, types and read queries"]
    ODBC["pyodbc · ODBC Driver 18"]
    DB[("SQL Server · ClassLedgerDB")]
    SSMS["SSMS · installation and lab work"]
    Local["Browser storage · theme, motion and syllabus notes"]
    UI <-->|"HTTP requests and JSON"| API
    API <-->|"Validate and select a query"| Rules
    API <-->|"Parameters and rows"| ODBC
    ODBC <-->|"T-SQL and results"| DB
    SSMS -.-> DB
    UI -.-> Local
```

[Architecture PNG](docs/diagrams/preview/architecture.png) · [Application block diagram](docs/diagrams/preview/block_flow.png) · [Technical requirements](docs/Planning-baseline.md#2-technical-requirements-document-trd)

### From requirements to the finished interface

The starting problem was a set of separate registers. A withdrawal written in a batch list also changes who should appear on a later attendance sheet and who should receive next month's invoice. A shared enrollment record gives those decisions a common source.

| Stage | Design decision | Deliverable |
|---|---|---|
| Requirements | Define one center, one operator and the academic workflows. | [Product requirements](docs/Planning-baseline.md#1-product-requirements-document-prd) |
| Data model | Establish keys, cardinalities and the meaning of an enrollment's final day. | [ERD and dictionary](#entity-relationship-diagram) |
| Database | Create tables in dependency order, add sample records and enforce cross-table rules. | [SQL Server scripts](#fresh-database) |
| Laboratory work | Exercise each DBMS concept against the same example records. | [Twelve reproducible exercises](#dbms-laboratory-guide) |
| Application | Expose validated operations through Flask and pyodbc. | [API contract](#flask-api) |
| Interface | Add searchable records, reports, responsive themes and optional Liquid Glass motion. | [Dashboard and controls](#using-the-dashboard) |
| Review | Compare the UI with SQL results and record the remaining limitations. | [Test evidence](docs/Verification.md) |

### How a register reaches the database

Consider a staff member marking attendance for Math A. The browser first asks for the roster eligible on that session date. When staff save a set of marks, the request succeeds or fails as a unit.

```mermaid
sequenceDiagram
    actor Staff
    participant UI as Browser
    participant API as Flask
    participant DB as SQL Server
    Staff->>UI: Open a session register
    UI->>API: GET /api/sessions/{id}/attendance
    API->>DB: Read eligible roster and marks
    DB-->>API: Include unmarked students
    API-->>UI: 200 with records
    Staff->>UI: Fill pending marks and save
    UI->>API: POST records
    API->>API: Validate fields and statuses
    API->>DB: Insert marks in one transaction
    alt All rows valid
        DB-->>API: Inserts accepted
        API->>DB: Commit
        API-->>UI: 201 with inserted count
        UI->>API: Refresh records and summaries
    else Duplicate or ineligible entry
        DB-->>API: Constraint or trigger error
        API->>DB: Roll back any open transaction
        API-->>UI: 409 duplicate or 422 ineligible
    end
```

The preview follows a separate path. It reads the bundled API responses directly in the browser and disables saves. SSMS is a database administration tool. A running Flask request never passes through SSMS.

## Entity relationship diagram

The central record is an **enrollment**. A student can attend multiple batches, and each batch can contain many students. Each enrollment identifies one student's agreement with one batch. Attendance, invoices and results use that enrollment ID so that the same student can have separate histories in different subjects.

```mermaid
erDiagram
    Guardians ||..o{ Students : has
    Students ||..o{ Enrollments : enrolls
    Teachers ||..o{ Batches : teaches
    Subjects ||..o{ Batches : "offered in"
    Batches ||..o{ Enrollments : contains
    Batches ||..o{ ClassSessions : holds
    ClassSessions ||--o{ Attendance : records
    Enrollments ||--o{ Attendance : receives
    Enrollments ||..o{ FeeInvoices : "billed for"
    FeeInvoices ||..o{ Payments : receives
    Batches ||..o{ Exams : conducts
    Enrollments ||--o{ Results : receives
    Exams ||--o{ Results : produces
```

Read each line from the double bar to the crow's foot. One parent can have **zero or many** child rows. Each child references **exactly one** parent on that line. A solid line means the parent key forms part of the child's primary key. A dashed line means the child has its own independent key.

**[Open the full ERD with all 66 attributes](docs/diagrams/preview/erd.png)** · [Editable Mermaid source](docs/diagrams/source/ERD.mmd) · [Data types, lengths and nullability](docs/Planning-baseline.md#28-data-dictionary) · [Relational schema](docs/Design-and-demo.md#relational-schema)

<details>
<summary><strong>Expand the physical ERD with primary, foreign and unique keys</strong></summary>

[![ClassLedger physical ER diagram with the 12 tables, their attributes and 13 foreign keys](docs/diagrams/preview/erd.png)](docs/diagrams/preview/erd.png)

The repeated labels A, B and C each mark a group of columns that must be unique together. For example, a student ID can appear many times in Enrollments, but the pair of student ID and batch ID can appear only once.

</details>

### The 12 tables in dependency order

| Table | Primary key | Foreign keys | What one row represents | Seed rows |
|---|---|---|---|---:|
| `Guardians` | `GuardianID` | — | One guardian and their contact details | 3 |
| `Students` | `StudentID` | `GuardianID` | One admission and student profile | 4 |
| `Teachers` | `TeacherID` | — | One teacher and employment status | 2 |
| `Subjects` | `SubjectID` | — | One subject with a unique name | 2 |
| `Batches` | `BatchID` | `SubjectID`, `TeacherID` | A teaching group, capacity and standard monthly fee | 3 |
| `Enrollments` | `EnrollmentID` | `StudentID`, `BatchID` | One student–batch agreement, dates, status and agreed fee | 6 |
| `ClassSessions` | `SessionID` | `BatchID` | A dated class with a time range and optional topic | 3 |
| `Attendance` | `SessionID` + `EnrollmentID` | Both primary key columns | One attendance mark for one eligible enrollment | 7 |
| `FeeInvoices` | `InvoiceID` | `EnrollmentID` | One charge for a billing month | 11 |
| `Payments` | `PaymentID` | `InvoiceID` | One installment against an invoice | 5 |
| `Exams` | `ExamID` | `BatchID` | One assessment with a date and maximum score | 2 |
| `Results` | `ExamID` + `EnrollmentID` | Both primary key columns | One recorded score for one eligible enrollment | 4 |

The schema has **12 primary keys, 13 foreign keys, 4 unique constraints, 4 defaults and 16 check constraints**. The four unique constraints protect `SubjectName`, the student–batch pair, the batch–date–start-time triple and the enrollment–billing-month pair.

### Data dictionary

These are the **66 stored columns** on the fresh installation, in the order returned by the SQL Server catalog for each table. The [table script](database/01_tables.sql) defines the constraints. The [planning dictionary](docs/Planning-baseline.md#28-data-dictionary) describes the original design.

**PK** identifies a row. **FK** references the named parent's primary key. **Identity** means SQL Server allocates the integer. Each FK is mandatory. A dash means no key or default is shown. Two fields marked PK in the same table form one composite key. The overview ERD shows relationships. The expanded ERD includes the attributes.

`NVARCHAR` accommodates Unicode names and remarks. `VARCHAR` covers phone text and fixed vocabularies. Fees use exact decimal values in BDT. A nullable mark in a **report** can come from a missing row even though the underlying score column is required.

<details>
<summary><strong>People and subjects</strong> · Guardians, Students, Teachers, Subjects</summary>

**`Guardians`**

| Field | SQL type | Nulls | Key or default | Meaning and rules |
|---|---|---|---|---|
| `GuardianID` | `INT` | No | PK, Identity | Stable contact key shared by siblings. |
| `GuardianName` | `NVARCHAR(100)` | No | — | Name used in the guardian picker. |
| `Phone` | `VARCHAR(20)` | No | — | Primary contact. Text preserves leading zeroes. |
| `Email` | `NVARCHAR(254)` | Yes | — | Optional email address. |
| `Address` | `NVARCHAR(250)` | Yes | — | Optional postal address. |

**`Students`**

| Field | SQL type | Nulls | Key or default | Meaning and rules |
|---|---|---|---|---|
| `StudentID` | `INT` | No | PK, Identity | One admitted student, even across several batches. |
| `GuardianID` | `INT` | No | FK → Guardians | Primary guardian. Several students can share this ID. |
| `StudentName` | `NVARCHAR(100)` | No | — | Full name. Names can repeat. |
| `DateOfBirth` | `DATE` | Yes | — | If supplied, Flask requires it on or before admission. |
| `Phone` | `VARCHAR(20)` | Yes | — | Personal contact, separate from the guardian phone. |
| `AdmissionDate` | `DATE` | No | — | Date the center admitted the student. |
| `StudentStatus` | `VARCHAR(15)` | No | Default `Active` | Active, Inactive or Graduated. Distinct from membership in a batch. |

**`Teachers`**

| Field | SQL type | Nulls | Key or default | Meaning and rules |
|---|---|---|---|---|
| `TeacherID` | `INT` | No | PK, Identity | Teaching staff identifier. |
| `TeacherName` | `NVARCHAR(100)` | No | — | Displayed on assigned batches. |
| `Phone` | `VARCHAR(20)` | No | — | Staff contact stored as text. |
| `Email` | `NVARCHAR(254)` | Yes | — | Optional staff email. |
| `JoiningDate` | `DATE` | No | — | Date the teacher joined the center. |
| `TeacherStatus` | `VARCHAR(15)` | No | Default `Active` | Active or Inactive. |

**`Subjects`**

| Field | SQL type | Nulls | Key or default | Meaning and rules |
|---|---|---|---|---|
| `SubjectID` | `INT` | No | PK, Identity | Subject catalog identifier. |
| `SubjectName` | `NVARCHAR(60)` | No | — | Unique subject label used by one or more batches. |
| `Description` | `NVARCHAR(200)` | Yes | — | Optional subject description. |

</details>

<details>
<summary><strong>Batches and enrollment periods</strong> · Batches, Enrollments</summary>

**`Batches`**

| Field | SQL type | Nulls | Key or default | Meaning and rules |
|---|---|---|---|---|
| `BatchID` | `INT` | No | PK, Identity | Identifier for a teaching group. |
| `SubjectID` | `INT` | No | FK → Subjects | One subject taught in this batch. |
| `TeacherID` | `INT` | No | FK → Teachers | One teacher responsible for this batch. |
| `BatchName` | `NVARCHAR(80)` | No | — | Display label. Resolve the batch by ID. |
| `AcademicLevel` | `NVARCHAR(40)` | No | — | Class or study level, such as Secondary. |
| `MonthlyFee` | `DECIMAL(10,2)` | No | — | Standard amount in BDT, at least zero. |
| `Capacity` | `SMALLINT` | No | — | Positive seat limit. Occupancy counts active enrollments. |
| `BatchStatus` | `VARCHAR(15)` | No | Default `Active` | Active, Inactive or Completed. The enrollment procedure requires Active. |

**`Enrollments`**

| Field | SQL type | Nulls | Key or default | Meaning and rules |
|---|---|---|---|---|
| `EnrollmentID` | `INT` | No | PK, Identity | Agreement referenced by marks, invoices and scores. |
| `StudentID` | `INT` | No | FK → Students | Student who holds this place. |
| `BatchID` | `INT` | No | FK → Batches | Teaching group. The student–batch pair is unique. |
| `EnrollmentDate` | `DATE` | No | — | First eligible day, inclusive. |
| `AgreedMonthlyFee` | `DECIMAL(10,2)` | No | — | Agreed BDT amount, at least zero. Omission on creation uses the batch price. |
| `EnrollmentStatus` | `VARCHAR(15)` | No | Default `Active` | Active, Withdrawn or Completed. |
| `EnrollmentEndDate` | `DATE` | Yes | — | Inclusive final day. Required for closed periods, never before the start. Active means NULL. |

</details>

<details>
<summary><strong>Sessions and attendance</strong> · ClassSessions, Attendance</summary>

**`ClassSessions`**

| Field | SQL type | Nulls | Key or default | Meaning and rules |
|---|---|---|---|---|
| `SessionID` | `INT` | No | PK, Identity | One scheduled class occurrence. |
| `BatchID` | `INT` | No | FK → Batches | Batch holding this session. |
| `SessionDate` | `DATE` | No | — | Calendar day used for roster eligibility. |
| `StartTime` | `TIME(0)` | No | — | Unique with batch and date. |
| `EndTime` | `TIME(0)` | No | — | Must be later than start on the same day. |
| `Topic` | `NVARCHAR(150)` | Yes | — | Optional lesson title. |

**`Attendance`**

| Field | SQL type | Nulls | Key or default | Meaning and rules |
|---|---|---|---|---|
| `SessionID` | `INT` | No | PK, FK → ClassSessions | First part of the key. Identifies the class. |
| `EnrollmentID` | `INT` | No | PK, FK → Enrollments | Second part of the key. Membership must cover the class date and batch. |
| `AttendanceStatus` | `VARCHAR(12)` | No | — | Present, Absent, Late or Excused. No row means unmarked. |
| `Remarks` | `NVARCHAR(200)` | Yes | — | Optional note about this mark. |

</details>

<details>
<summary><strong>Invoices and payments</strong> · FeeInvoices, Payments</summary>

**`FeeInvoices`**

| Field | SQL type | Nulls | Key or default | Meaning and rules |
|---|---|---|---|---|
| `InvoiceID` | `INT` | No | PK, Identity | Identifier for an issued charge. |
| `EnrollmentID` | `INT` | No | FK → Enrollments | Billed enrollment. One invoice per enrollment and month. |
| `BillingMonth` | `DATE` | No | — | First day of an overlapping month. |
| `AmountDue` | `DECIMAL(10,2)` | No | — | Issued BDT charge, at least zero. Fixed at issue time. |
| `DueDate` | `DATE` | No | — | Date chosen by the operator, on or after the month start. |

**`Payments`**

| Field | SQL type | Nulls | Key or default | Meaning and rules |
|---|---|---|---|---|
| `PaymentID` | `INT` | No | PK, Identity | One installment. Always keep this ID when reconciling receipts. |
| `InvoiceID` | `INT` | No | FK → FeeInvoices | Invoice receiving this installment. |
| `AmountPaid` | `DECIMAL(10,2)` | No | — | Strictly positive BDT amount, subject to the available balance. |
| `PaymentDate` | `DATE` | No | — | Day cash was received. Used for the monthly collection KPI. |
| `PaymentMethod` | `VARCHAR(20)` | No | — | Cash, Bank Transfer or Mobile Banking. |
| `TransactionReference` | `NVARCHAR(100)` | Yes | — | Optional receipt or transfer reference. No uniqueness guarantee. |

</details>

<details>
<summary><strong>Exams and results</strong> · Exams, Results</summary>

**`Exams`**

| Field | SQL type | Nulls | Key or default | Meaning and rules |
|---|---|---|---|---|
| `ExamID` | `INT` | No | PK, Identity | One assessment. |
| `BatchID` | `INT` | No | FK → Batches | Batch being assessed. |
| `ExamName` | `NVARCHAR(100)` | No | — | Displayed assessment name. |
| `ExamDate` | `DATE` | No | — | Date used to determine roster eligibility. |
| `TotalMarks` | `DECIMAL(6,2)` | No | — | Strictly positive maximum score. |

**`Results`**

| Field | SQL type | Nulls | Key or default | Meaning and rules |
|---|---|---|---|---|
| `ExamID` | `INT` | No | PK, FK → Exams | First part of the key. Identifies the assessment. |
| `EnrollmentID` | `INT` | No | PK, FK → Enrollments | Second part of the key. Must match the exam batch and date. |
| `MarksObtained` | `DECIMAL(6,2)` | No | — | Zero through the exam maximum. A missing row means pending. |
| `Remarks` | `NVARCHAR(200)` | Yes | — | Optional feedback on this score. |

</details>

### Why the design targets Third Normal Form

| Normal form | Design decision | Practical effect |
|---|---|---|
| **1NF** | Every class meeting and installment has its own row. | A second payment adds a row without changing the first payment or adding another column. |
| **2NF** | A mark depends on both parts of its composite key. | `ExamID` identifies the exam and `EnrollmentID` identifies the learner's agreement. A score requires both. |
| **3NF** | Guardian contact details, teacher details and subject names live with their respective entities. | Updating a guardian's phone once covers both siblings. A batch references its teacher without copying that teacher's contact details. |

Three columns deliberately represent different fee facts. `Batches.MonthlyFee` is the standard price, `Enrollments.AgreedMonthlyFee` is the student's agreement, and `FeeInvoices.AmountDue` is the amount issued for a particular month. Changing a standard fee should preserve earlier agreements and charges. SQL views calculate balances and percentages when queried.

<details>
<summary><strong>Normalization walkthrough</strong> · Why the enrollment, invoice and payment keys differ</summary>

Imagine a single spreadsheet containing a student, their guardian's phone, the batch teacher, the September fee, two payments and each attendance mark. There is no single meaning for a row. Two installments joined to two class marks can produce four rows for one student in one month.

- **Update anomaly.** Changing Meera's phone in only one sibling's row leaves the other copy out of date. In ClassLedger, `GuardianID → GuardianName, Phone, Email, Address`.
- **Insertion anomaly.** An empty Math B needs a teacher, subject and capacity before it has any students. Its row exists independently of an enrollment.
- **Deletion anomaly.** A teacher's employment details must survive the absence of any active batches. The teacher has a separate key.
- **Partial dependency.** `ExamID` determines the exam date and total marks. Only `(ExamID, EnrollmentID)` determines a particular score. Putting the maximum on every result would repeat information dependent on part of a composite key.
- **Transitive dependency.** A batch identifies a teacher, and that teacher identifies a phone. Store the phone in `Teachers` and join by ID.
- **Candidate keys.** `EnrollmentID` and `(StudentID, BatchID)` each identify one agreement under the current no-reentry rule. `InvoiceID` and `(EnrollmentID, BillingMonth)` each identify a charge. An installment needs its own ID because one invoice may receive several payments.

These dependencies explain the 3NF target under the stated business rules. A future policy allowing withdrawal and rejoining the same batch would require a new period uniqueness rule and an overlap check. It would affect billing as well as enrollment.

</details>

## Database logic

### Eligibility and historical records

An active enrollment has a `NULL` end date. A completed or withdrawn enrollment requires an `EnrollmentEndDate` on or after its start date. **The final day counts.** An event is eligible when its batch matches and its date falls inside that interval.

Chen Wei's Math A enrollment runs from 5 to 20 September 2026. His Algebra result on the 20th is valid. He leaves the Math A roster on the 21st and remains eligible for Physics A through a separate enrollment. A check of his current student status alone would miss that distinction.

### Fees and installments

- A single day of enrollment in a month qualifies for the full agreed monthly charge. There is no daily proration. The billing month is stored as its first day.
- One invoice may receive multiple payments through **Cash**, **Bank Transfer** or **Mobile Banking**. The invoice fixes the enrollment, billing month and issued amount.
- A zero balance is **Settled**, including an invoice with a zero charge. Positive balances are **Unpaid** or **Partially paid**. Overdue status starts after the due date according to the SQL Server date.
- All money is in Bangladeshi taka (BDT, ৳). SQL Server stores amounts as `DECIMAL(10,2)`. The API serializes money with two decimal places.

**Worked example.** Math A costs ৳1,000.00 per month. Bilal agreed to ৳800.00 and paid ৳300.00 in September, leaving ৳500.00. Asha paid ৳600.00 and ৳400.00 against a single ৳1,000.00 invoice. The invoice view groups installments by invoice before joining charges, so Asha's invoice contributes exactly ৳1,000.00 to total billing.

[![September invoice list with settled, partially paid, unpaid and zero-fee examples](docs/ui/september-invoices.png)](docs/ui/september-invoices.png)

### Four views

| SQL view | Unit of a result row | How the application uses it |
|---|---|---|
| `vw_StudentEnrollmentDetails` | One enrollment | Student, batch, subject, teacher, agreed fee and enrollment dates |
| `vw_AttendanceSummary` | One enrollment | Eligible sessions, status counts, missing marks, incomplete registers and attendance percentage |
| `vw_InvoiceBalances` | One invoice | Charge, payment count, paid total, balance, payment status and overdue flag |
| `vw_ExamResultDetails` | One eligible enrollment per exam | Recorded score and percentage or a pending result |

[View definitions](database/03_views.sql)

### Worked reports

#### A class register and a student report answer different questions

The first step is to find students who were eligible **on the day of the event**. Joining enrollments to sessions on batch and both date bounds produces eight eligible attendance opportunities across three meetings. A left join to seven saved marks retains the eighth opportunity, Diya's missing entry. Starting the query from `Attendance` alone would make that gap disappear.

| Enrollment | Eligible | Present | Late | Absent | Excused | Missing | Rate | Incomplete registers | API provisional |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| Asha · Math A | 2 | 1 | 0 | 1 | 0 | 0 | 50% | 1 | true |
| Bilal · Math A | 2 | 1 | 1 | 0 | 0 | 0 | 100% | 1 | true |
| Chen · Math A | 1 | 0 | 0 | 0 | 1 | 0 | — | 0 | false |
| Diya · Math A | 1 | 0 | 0 | 0 | 0 | 1 | — | 1 | true |
| Asha · Physics A | 1 | 1 | 0 | 0 | 0 | 0 | 100% | 0 | false |
| Chen · Physics A | 1 | 0 | 1 | 0 | 0 | 0 | 100% | 0 | false |

The student rate uses `100 × (Present + Late) / (Present + Late + Absent)`. The SQL expression uses `NULLIF` to avoid division by zero. Chen has an explicit excuse. Diya has no recorded decision. Both produce a null percentage for different reasons.

**Known reporting issue.** A windowed maximum by session flags a session if any eligible mark is missing. The view sums these flags per enrollment into `IncompleteRegisters`. The API currently tests that sum to produce `is_provisional`. As a result, Diya's missing mark also flags Asha and Bilal. Adding the column down this table gives three flagged memberships for **one** incomplete session.

Run this diagnostic in SSMS. It compares the current behavior with the proposed individual rule without changing the view or API.

```sql
SELECT StudentName, BatchName, MissingMarks, IncompleteRegisters,
       CASE WHEN IncompleteRegisters > 0 THEN 1 ELSE 0 END AS CurrentFlag,
       CASE WHEN MissingMarks > 0 THEN 1 ELSE 0 END AS IndividualFlag
FROM dbo.vw_AttendanceSummary
WHERE (IncompleteRegisters > 0 AND MissingMarks = 0)
   OR (IncompleteRegisters = 0 AND MissingMarks > 0)
ORDER BY BatchName, StudentName;
```

On the original seed the two differences are **Asha Shah and Bilal Ahmed in Math A**. Separating the individual and session flags is scheduled for Group 4. The current report displays missing marks and the provisional flag. The API also returns the count of incomplete registers.

#### Following a fee from agreement to receipt

| Case | Charge and receipts | What the report should say |
|---|---|---|
| Asha, September Math A | ৳1,000.00 issued. Cash ৳600.00 on 10 September and bank transfer ৳400.00 on 25 September. | Two history entries, one settled invoice, zero balance |
| Bilal, September Math A | Standard ৳1,000.00, agreed ৳800.00, paid ৳300.00 | Partially paid, ৳500.00 outstanding |
| Chen, September Math A | Enrolled 5–20 September, agreed ৳1,000.00, no payment | Full monthly charge outstanding. No October Math A invoice. |
| Diya, September and October Math A | Two zero-fee invoices and no installments | Both settled. Neither contributes cash to the dashboard. |
| Math B | No original enrollment or invoice | No invoice. This differs from an issued invoice with a zero balance. |

For the original 11 invoices, **5 are settled, 1 is partially paid and 5 are unpaid**. Outstanding fees lists the six with positive balances. The overdue flag can change when the server date passes the due date, without any change in payment history.

<details>
<summary><strong>SSMS experiment</strong> · How an ordinary join can overstate billing by ৳1,000.00</summary>

The first query is deliberately incorrect for billing. Asha's Math A amount appears once per payment. The second query sums at the invoice level.

```sql
SELECT COUNT(*) AS JoinedRows, SUM(i.AmountDue) AS RepeatedCharges
FROM dbo.FeeInvoices AS i
LEFT JOIN dbo.Payments AS p ON p.InvoiceID = i.InvoiceID
WHERE i.BillingMonth IN ('20260901','20261001');

SELECT COUNT(*) AS Invoices, SUM(AmountDue) AS Billed,
       SUM(TotalPaid) AS Received, SUM(Balance) AS Outstanding
FROM dbo.vw_InvoiceBalances
WHERE BillingMonth IN ('20260901','20261001');
```

Expect 12 joined rows and an incorrect ৳8,000.00 in the first result. The second gives 11 invoices, ৳7,000.00 billed, ৳2,500.00 received and ৳4,500.00 outstanding. `SUM(DISTINCT AmountDue)` would discard legitimate equal-priced invoices. Group the payments by `InvoiceID` before joining them to invoices, as the view does.

</details>

#### Interpreting examination results

| Assessment | Eligible and recorded | Reasoning |
|---|---|---|
| Algebra quiz · 20 September | Asha 40/50, Bilal 0/50, Chen 45/50 | Three results. Zero counts in the mean of 85 ÷ 3 = 28.33 marks. Diya joined the following day. |
| Mechanics quiz · 21 September | Asha 64/80, Chen pending | Two eligible learners, one recorded result. The mean of recorded marks is 64. A pending row contributes neither marks nor an attempt. |

The exam report has **five eligible rows** for **four stored results**. Divide the recorded mark by that exam's maximum to compare percentages. Asha's two different raw scores both equal 80%.

### Three transactional procedures

| Procedure | What happens inside the transaction |
|---|---|
| `usp_CreateEnrollment` | Locks the batch, verifies the student exists, checks duplicate membership, batch status and available capacity, then uses the agreed fee or the standard fee. |
| `usp_IssueInvoice` | Locks the enrollment, checks overlap with the requested billing month and copies the agreed charge onto the invoice. |
| `usp_RecordPayment` | Locks the invoice, checks the proposed installment against existing payments and inserts it if allowed. |

The procedures use `UPDLOCK` and `HOLDLOCK` on the relevant parent record to coordinate competing writes. They run with `XACT_ABORT ON` and use `TRY/CATCH` to roll back failures. The Flask connection also has autocommit disabled, so the request controls the final transaction outcome.

[Procedure definitions](database/05_workflows.sql)

<details>
<summary><strong>Eight triggers and the integrity rule each protects</strong></summary>

All eight are SQL Server `AFTER` triggers. They inspect sets of changed rows through `inserted` and, when comparing old values, `deleted`. A failing rule raises an error for the statement.

| Trigger | Event | Rule |
|---|---|---|
| `trg_Attendance_ValidateBatch` | Insert, update | Session and enrollment must share a batch and eligible date. |
| `trg_Results_ValidateBatchAndMarks` | Insert, update | Match the exam batch and date. Reject scores above the exam total. |
| `trg_Payments_PreventOverpayment` | Insert, update | Compare summed payments for each affected invoice with its issued charge. |
| `trg_Batches_CheckCapacity` | Update | Reject capacity below the occupied seat count. |
| `trg_Enrollments_CheckHistory` | Insert, update | Check active capacity and protect linked attendance, invoices and results against incompatible enrollment changes. |
| `trg_ClassSessions_CheckHistory` | Update | Preserve the eligibility of recorded attendance when a session changes. |
| `trg_Exams_CheckHistory` | Update | Preserve eligibility and score limits for existing results. |
| `trg_FeeInvoices_CheckHistory` | Update | Keep the issued amount, enrollment and billing month fixed. |

A procedure coordinates the steps of a supported operation. A trigger can also protect the affected table when someone writes directly in SSMS. For example, the payment procedure checks the amount before insertion and the payment trigger checks the resulting total. A foreign key alone cannot enforce that aggregate rule.

[Trigger definitions](database/04_integrity.sql)

</details>

### Where validation and transactions begin and end

| Boundary | Responsibility | Example of a failure caught here |
|---|---|---|
| Browser | Offer choices from loaded records and submit only the pending register entries the operator selected. | A required input is missing. |
| Flask | Check JSON structure, allowed fields, types, dates, ranges and route context before sending parameters to SQL Server. | End time equals start time, HTTP 400. |
| Table | Keep required values, identity, uniqueness, references and conditions on one row valid on every write. | Two invoices have the same enrollment and month, HTTP 409. |
| Procedure | Coordinate a read, decision and insertion while protecting the relevant parent row. | Another student took the last seat, HTTP 409. |
| Trigger | Validate the resulting set, including relationships that a row check alone cannot express. | A score exceeds the linked exam maximum, SQL 51103 and HTTP 422. |
| View | Join related rows, preserve missing records and calculate measures used by reports. | A missing score appears as Pending instead of disappearing from the report. |

**Request lifetime.** Flask opens a pyodbc connection with a five-second connection timeout, a 15-second statement timeout and autocommit disabled. It checks the selected database, uses a cursor, and exits the connection context on success or exception. The context commits on success and rolls back on an exception. The outer closing contexts release the cursor and connection.

**One register, one outcome.** The endpoint locks the parent session or exam for the request with `HOLDLOCK`. It validates the full array and passes the rows to `executemany`. This can execute multiple statements. The surrounding transaction makes the request atomic. A valid first row and invalid second row must leave the first row pending. A trigger must still handle every affected row if a single SSMS statement changes several records.

**Two operators competing for one seat.** In the supported procedure, an update lock on the batch is held through the capacity decision. A second request for the same batch waits and then sees the committed count. Payment posting uses the same idea with the invoice as parent. A procedure's inner `COMMIT` can reduce SQL Server's transaction nesting count while the outer request still controls durability. A rollback can undo the entire transaction.

**Reading error numbers.** SQL 51101 and 51102 reject mismatched attendance and result eligibility. 51103 rejects an excessive score, 51104 an excessive payment and 51105 a capacity breach. 51106 protects historical records. 51110–51112 distinguish a missing enrollment, invalid billing period and missing invoice. Duplicate key and foreign key errors can originate from SQL Server's own constraints. Flask translates recognized errors into API codes.

> **Retry carefully.** A connection loss after submission leaves the caller uncertain whether a commit succeeded. Reload the register or payment history and check the database first. A payment reference is optional and has no unique constraint. Blindly resending a payment can record a second valid installment.

## Flask API

[backend/app.py](backend/app.py) serves the web client and implements routes, connection handling and error responses. [backend/model.py](backend/model.py) defines accepted fields, data types, read queries and sort orders. Table and column names come from the application. User values are bound as SQL parameters.

Paths below are relative to `http://127.0.0.1:5000`. Replace `{id}` with an ID returned by the corresponding collection. Requests containing a body use `Content-Type: application/json` and `snake_case` fields.

| Method | Path | Purpose |
|---|---|---|
| GET | `/api/health` | Check connectivity and selected database |
| GET, POST | `/api/guardians`, `/api/students`, `/api/teachers`, `/api/subjects`, `/api/batches` | List or create master records. Add `?q=Shah` to search a collection by name. |
| PATCH | `/api/{resource}/{id}` | Edit selected fields of one of the five master resources above |
| GET, POST | `/api/enrollments` | List enrollment details or enroll a student in a batch |
| GET, POST | `/api/sessions` | List or schedule class sessions |
| GET, POST | `/api/sessions/{id}/attendance` | Read the eligible roster or insert pending attendance marks |
| GET, POST | `/api/invoices` | List invoice balances or issue a monthly invoice |
| GET | `/api/payments` | List payment history |
| POST | `/api/invoices/{id}/payments` | Record an installment against the specified invoice |
| GET, POST | `/api/exams` | List or create assessments |
| GET, POST | `/api/exams/{id}/results` | Read an exam roster or insert pending scores |
| GET | `/api/reports/attendance`, `/api/reports/outstanding-fees` | Attendance summaries and invoices with positive balances |
| GET | `/api/reports/payments`, `/api/reports/results` | Payment history and eligible exam results |

### Request and response reference

The API uses JSON. Collection names are plural. A successful list request returns an object containing an array, even when the array is empty. Most successful create requests return a **singular** resource object with its generated identifier. A create response contains the submitted and assigned fields. Read the collection again for joined names, computed values and balances.

<details>
<summary><strong>GET response reference</strong> · Every collection, exact field names and seed counts</summary>

Use `/api/` before each path. The last column lists the fields in a single result object. Key order in JSON is immaterial. The row counts are for the original seed.

| Path | Array key | Rows | Fields per row |
|---|---|---:|---|
| `guardians` | `guardians` | 3 | `address`, `email`, `guardian_id`, `guardian_name`, `phone` |
| `teachers` | `teachers` | 2 | `email`, `joining_date`, `phone`, `teacher_id`, `teacher_name`, `teacher_status` |
| `subjects` | `subjects` | 2 | `description`, `subject_id`, `subject_name` |
| `students` | `students` | 4 | `admission_date`, `date_of_birth`, `guardian_id`, `guardian_name`, `phone`, `student_id`, `student_name`, `student_status` |
| `batches` | `batches` | 3 | `academic_level`, `active_enrollments`, `batch_id`, `batch_name`, `batch_status`, `capacity`, `monthly_fee`, `subject_id`, `subject_name`, `teacher_id`, `teacher_name` |
| `enrollments` | `enrollments` | 6 | `agreed_monthly_fee`, `batch_id`, `batch_name`, `enrollment_date`, `enrollment_end_date`, `enrollment_id`, `enrollment_status`, `student_id`, `student_name`, `subject_name`, `teacher_name` |
| `sessions` | `sessions` | 3 | `batch_id`, `batch_name`, `end_time`, `session_date`, `session_id`, `start_time`, `topic` |
| `exams` | `exams` | 2 | `batch_id`, `batch_name`, `exam_date`, `exam_id`, `exam_name`, `total_marks` |
| `invoices` | `invoices` | 11 | `amount_due`, `balance`, `batch_name`, `billing_month`, `due_date`, `enrollment_id`, `invoice_id`, `is_overdue`, `payment_count`, `payment_status`, `student_name`, `total_paid` |
| `payments` | `payments` | 5 | `amount_paid`, `batch_name`, `billing_month`, `invoice_id`, `payment_date`, `payment_id`, `payment_method`, `student_name`, `transaction_reference` |
| `reports/attendance` | `attendance` | 6 | `absent_count`, `attendance_percent`, `batch_name`, `eligible_sessions`, `enrollment_id`, `excused_count`, `incomplete_registers`, `is_provisional`, `late_count`, `missing_marks`, `present_count`, `student_name` |
| `reports/outstanding-fees` | `outstanding_fees` | 6 | `amount_due`, `balance`, `batch_name`, `billing_month`, `due_date`, `enrollment_id`, `invoice_id`, `is_overdue`, `payment_count`, `payment_status`, `student_name`, `total_paid` |
| `reports/results` | `results` | 5 | `batch_name`, `enrollment_id`, `exam_date`, `exam_id`, `exam_name`, `marks_obtained`, `remarks`, `result_status`, `score_percent`, `student_name`, `total_marks` |
| `reports/payments` | `payments` | 5 | `amount_paid`, `batch_name`, `billing_month`, `invoice_id`, `payment_date`, `payment_id`, `payment_method`, `student_name`, `transaction_reference` |
| `sessions/{id}/attendance` | `records` | Per event | `attendance_status`, `enrollment_id`, `remarks`, `student_name` |
| `exams/{id}/results` | `records` | Per event | `enrollment_id`, `marks_obtained`, `remarks`, `student_name` |

`?q=` filters the five master collections by a substring of their name. Flask trims the term and rejects more than 100 characters. SQL Server uses `CHARINDEX` and the database collation. Blank searches return the full list. Other collections do not apply this name filter. There is no pagination.

Students, subjects, batches, teachers and guardians are ordered by name and ID. Sessions and exams put the newest date first. Invoices use billing month descending, payment history uses payment date descending, and outstanding fees use due date ascending. Both payment URLs return the same underlying records.

For the seeded Math A session on 21 September, the roster contains Asha, Bilal and Diya, including Diya's unmarked row. A single row from the response looks like this.

```json
{
  "attendance_status": null,
  "enrollment_id": 4,
  "remarks": null,
  "student_name": "Diya Shah"
}
```

</details>

<details>
<summary><strong>POST and PATCH reference</strong> · Required fields, optional values and response keys</summary>

| POST path after `/api/` | Required body fields | Optional fields and defaults | Success key |
|---|---|---|---|
| `guardians` | `guardian_name`, `phone` | `email`, `address` | `guardian` |
| `students` | `student_name`, `guardian_id`, `admission_date` | `date_of_birth`, `phone`, `student_status` = Active | `student` |
| `teachers` | `teacher_name`, `phone`, `joining_date` | `email`, `teacher_status` = Active | `teacher` |
| `subjects` | `subject_name` | `description` | `subject` |
| `batches` | `batch_name`, `subject_id`, `teacher_id`, `academic_level`, `monthly_fee`, `capacity` | `batch_status` = Active | `batch` |
| `enrollments` | `student_id`, `batch_id`, `enrollment_date` | `agreed_monthly_fee` = batch price | `enrollment` |
| `sessions` | `batch_id`, `session_date`, `start_time`, `end_time` | `topic` | `session` |
| `invoices` | `enrollment_id`, `billing_month`, `due_date` | — | `invoice` |
| `invoices/{id}/payments` | `amount_paid`, `payment_date`, `payment_method` | `transaction_reference` | `payment` |
| `exams` | `batch_id`, `exam_name`, `exam_date`, `total_marks` | — | `exam` |
| `sessions/{id}/attendance` | Per record — `enrollment_id`, `attendance_status` | `remarks` | `inserted_count` |
| `exams/{id}/results` | Per record — `enrollment_id`, `marks_obtained` | `remarks` | `inserted_count` |

- **Master edits.** PATCH is limited to guardians, students, teachers, subjects and batches. Send at least one field from the corresponding row. Omitted fields keep their current values. An accepted edit returns HTTP 200 and `{"status":"updated"}`. Do not include the ID in the body.
- **Registers.** Wrap one or more entries in `{"records":[…]}`. Each entry uses an enrollment ID. The URL identifies the session or exam. Success returns the event ID and `inserted_count`. Existing marks cannot be replaced by posting them again.
- **Text.** Required strings are trimmed and cannot be blank. Optional nullable values accept JSON `null` or an empty string. Phone fields are ASCII strings up to 20 characters. The name and email length limits are in the [dictionary](#data-dictionary). The API's text checks do not verify email ownership or phone validity.
- **IDs.** Use positive JSON integers, without quotes. Capacity must be between 1 and 32,767. Do not send generated IDs, joined display names or report fields as extra input.
- **Numbers.** Use values like `"800.00"` for amounts and `"40.50"` for marks. No grouping commas, signs, currency symbols or scientific notation. The API allows up to eight whole digits for money, four for marks and at most two fractional digits. Payments and exam totals must be positive. A fee or recorded mark may be zero.
- **Dates and time.** Send `YYYY-MM-DD` and 24-hour `HH:MM` or `HH:MM:SS`. A supplied birth date must be on or before admission. Each invoice month starts on day one. The due date can equal or follow that day.
- **Output.** Money and stored marks are strings with two decimal places. Percentages are JSON numbers or `null`, SQL bits are booleans, and dates and times are ISO strings. A missing value and a recorded zero have different meanings.

</details>

<details>
<summary><strong>HTTP outcomes</strong> · How to diagnose a rejected write</summary>

| Status | Meaning here | Checks |
|---|---|---|
| 200 | Successful read or master edit | Inspect the list, health response or update status. |
| 201 | Insert accepted | Retain the returned ID or verify the register count. |
| 400 | Invalid body, field, range or date | Inspect `message`, including `invalid_time_range` and unknown or missing fields. |
| 404 | Resource or referenced record missing | Confirm IDs with a fresh GET. Known examples include `guardian_not_found` and `invoice_not_found`. |
| 409 | Conflict with current state | Check duplicate membership, register entry, start time, invoice, capacity, closed batch or overpayment. Refresh before retrying a concurrency conflict. |
| 415 | Wrong media type | Send `Content-Type: application/json`. |
| 422 | A relational or business rule failed | Examples include `ineligible_enrollment`, `invalid_marks`, `billing_period` or a constraint failure. |
| 503 | Database configuration or unhandled database problem | Check the Flask terminal, target instance, permissions, driver, certificate and installed SQL objects. |

For a cross-batch attendance entry the application error body is as follows.

```json
{
  "status": "error",
  "code": "ineligible_enrollment",
  "message": "Attendance requires a matching batch and eligible date."
}
```

Check the HTTP status together with the body. The exception handlers translate known SQL diagnostics. A new or unrecognized database error can fall through to a generic 503 response. Never paste connection strings or private student information into an issue.

</details>

For a complete sequence using only Python's standard library on the client, see the [practice scenario](#practice-scenario).

### Read a student record

Keep Flask running and open a second PowerShell window.

```powershell
$base = 'http://127.0.0.1:5000/api'
(Invoke-RestMethod "$base/students?q=Shah").students |
    Select-Object student_id, student_name, guardian_name
```

On the untouched seed, Asha Shah and Diya Shah both reference Meera Shah. This query reads the local database. The global search in the browser filters records that the application has already loaded.

### Submit an attendance mark

Use a disposable database for writes. First call `GET /api/sessions` to identify the session. Then call `GET /api/sessions/{id}/attendance`. Choose a row whose `attendance_status` is `null`. Use its **enrollment ID**, which can differ from the student ID.

For example, if the unmarked row has `enrollment_id` 4, the following is a request body for `POST /api/sessions/{id}/attendance`.

```json
{
  "records": [
    { "enrollment_id": 4, "attendance_status": "Present" }
  ]
}
```

A successful one-row submission returns HTTP 201 with `inserted_count` equal to 1. Repeating that submission returns 409. A record belonging to another batch fails with 422 and the request rolls back. The register accepts pending marks only.

Use ISO dates such as `2026-09-21` and times such as `09:00` or `09:00:00`. Amounts and marks accept at most two fractional digits. Invalid input can return 400, absent resources 404, and a non-JSON write 415. A database connection or configuration failure returns 503. Error responses include `status`, `code` and `message`.

## Using the dashboard

The current interface has seven workspaces. The sidebar collapses on desktop and opens as a drawer on small screens. On phones, active batches become stacked cards. Wide report tables scroll within their own panels.

| Workspace | Typical task |
|---|---|
| **Dashboard** | Review the schedule, student count, active batches, attendance, payments and fee overview. Open **Add Student** or **Mark Attendance**. |
| **Batches & Schedules** | Create subjects, assign teachers to batches, enroll students, check capacity and schedule sessions. |
| **Students** | Register a guardian, link a new student to that guardian, and maintain student and teacher details. |
| **Attendance** | Open a session, record pending marks and inspect attendance summaries. |
| **Fee Management** | Issue monthly invoices, record installments and review outstanding balances. |
| **Exams & Results** | Create an exam, open **Scores** and review each eligible student's result. |
| **Reports** | Inspect attendance, outstanding fees, payment history and exam performance. |

### Screen guide

Start in the **local Flask edition** to enter data. In the offline edition the same navigation lets you inspect the examples and forms. Open the sections below for the actual screens and the order in which records are needed.

<details>
<summary><strong>1 · Admit a student and assign a place</strong></summary>

1. Open **Students → Guardians**. Search before creating another contact. If two students share a guardian, reuse the same guardian ID.
2. Open **Students → Students** or the dashboard's **Add Student** action. Provide the name, guardian and admission date. Add a phone or birth date only when available.
3. Under **Students → Teachers**, confirm the teacher exists. Under **Batches & Schedules → Subjects**, confirm the subject exists.
4. In **Batches**, select one subject and one teacher, enter the academic level, monthly fee and capacity, and check the batch status.
5. Open **Enrollments**. Select the student and batch, check that the student is active and the enrollment starts on or after admission, and enter the start date. Leaving the agreed fee blank uses the batch price. Entering `0` explicitly gives a zero-fee agreement.
6. Reopen **Batches** and check the active count. An admission creates a profile. Only an enrollment occupies a seat.

[![Student list showing admission dates and linked guardians for four students](docs/ui/students.png)](docs/ui/students.png)

[![Batches showing two subjects, teacher assignments, capacity and monthly fees](docs/ui/batches.png)](docs/ui/batches.png)

</details>

<details>
<summary><strong>2 · Teach, take attendance and record a score</strong></summary>

1. Schedule the class under **Batches & Schedules → Sessions**. Enter the batch, date, start and end times. The topic is optional.
2. Under **Attendance → Sessions**, select **Register** for that date and batch. Check the eligible list. Choose a status only where the decision is known, then **Save register**. Unselected entries remain open.
3. Under **Reports → Attendance summary**, compare the learner's eligible sessions, missing marks, percentage and provisional indicator. See the [worked example](#worked-reports) before interpreting provisional status.
4. Under **Exams & Results → Exams**, create an assessment with its maximum marks. Open **Scores** and fill the pending entries. Enter `0` for an actual zero. Leave ungraded entries blank.
5. Inspect **Exam results**. A saved score has a percentage and Recorded status. A blank entry remains Pending. Double-check marks before saving because both registers are insert-only.

[![Attendance report showing Asha and Bilal with no missing marks and a provisional indicator](docs/ui/attendance-report.png)](docs/ui/attendance-report.png)

</details>

<details>
<summary><strong>3 · Bill an enrollment and reconcile the cash</strong></summary>

1. Under **Fee Management → Invoices**, choose an enrollment, the billing month and a due date. The form sends the month as its first day. The server takes the issued amount from the agreement. Invoices are issued individually.
2. Locate the invoice with a positive balance and select **Record payment**. Enter the amount actually received, the payment date, method and optional reference. For an installment, use the same invoice again for the balance.
3. Compare **Payments** and **Reports → Payment history**. Each saved installment appears once in each listing.
4. Check **Outstanding fees**. Only positive balances appear. A settled invoice remains visible under Invoices and its payments remain visible in history.
5. Compare **Monthly Fee Collection** by payment date with invoice balances by billing month. For example, paying an October charge in November changes October's balance and November's collections.

</details>

### Reading the four dashboard figures

The preview uses **Monday, 21 September 2026** as its class date. Financial totals cover the full seeded month, including later payments. Flask uses the current day in **Asia/Dhaka** for the dashboard. Refresh the page after midnight or after changes made outside the app.

| Card | Preview | Calculation |
|---|---:|---|
| Total Students | 4 | Count all student profiles. Asha counts once even though she attends two batches. |
| Active Batches | 3 | Count batches with active status. Two of them have a session on the demo day. |
| Today's Attendance | 75% | Three attended marks out of four counted marks. One additional mark is missing. |
| Monthly Fee Collection | ৳2,500.00 | Sum the five payments dated in September, regardless of invoice month. |

**Attendance** = 100 × (Present + Late) ÷ (Present + Late + Absent). Excused and unmarked entries are excluded. An empty denominator displays a dash. The daily metric counts attendance opportunities across sessions, so one student attending two classes contributes twice.

**Batch fee status** uses invoices for the displayed billing month. **Pending** means an issued invoice has a positive balance. **Paid** means every issued balance is zero. **No invoice** means there are no invoices for the batch that month. A paid badge alone cannot establish that every eligible enrollment has been billed.

### Liquid Glass and accessibility

The current interface keeps neutral surfaces around dense tables and uses teal-to-blue gradients for the welcome banner, primary actions and active navigation. Status labels accompany colors so a user can read the meaning directly.

- **Light and dark modes.** The first visit follows the device preference. Use the sun or moon in the header to switch. The browser remembers the preference when storage is available.
- **Glass motion.** A translucent drop follows the pointer, stretches with movement and fades at rest. A reflective outline moves between controls. Buttons respond with a short ripple. The effect leaves the native cursor and click targets intact.
- **Motion controls.** Use **Admin → Glass motion** to opt out. Pointer effects are disabled for touch-only devices, reduced motion and forced colors. The switch is hidden in those cases.
- **Keyboard and alerts.** Press **Ctrl+K** or **⌘K** for global search. Use **Escape** to dismiss an open menu or dialog. The bell links to unmarked attendance, open invoice balances and pending exam scores.
- **Syllabus progress.** The demo uses labeled examples. In Flask, choose **Set progress** and enter a whole percentage from 0 to 100. The note belongs to this browser, site address and batch ID. It is never saved in SQL Server. Clearing local storage removes it. Clear old notes if you switch databases at the same address.

[![Dark-mode ClassLedger dashboard showing the Liquid Glass highlight on the attendance card](docs/ui/dashboard-dark.png)](docs/ui/dashboard-dark.png)

<details>
<summary><strong>More screenshots · Attendance, exam results and mobile layout</strong></summary>

**Attendance register** — Two recorded values remain visible while Diya's entry is still open.

[![Math A register for 21 September showing an unmarked student](docs/ui/math-register.png)](docs/ui/math-register.png)

**Exam results** — A missing result and a recorded zero produce different statuses.

[![Exam results showing a pending score and a recorded zero](docs/ui/exam-results.png)](docs/ui/exam-results.png)

**Mobile dashboard**

<img src="docs/ui/mobile.png" width="360" alt="Mobile dashboard with compact navigation and stacked batch details">

</details>

### How the interface is built

[web/index.html](web/index.html) defines the page shell, navigation, dialog and dashboard template. [web/app.js](web/app.js) handles requests, forms, registers and tables. [web/dashboard.js](web/dashboard.js) calculates dashboard summaries, searches loaded records and manages theme preferences. [web/style.css](web/style.css) defines the color tokens and responsive layouts.

[web/glass.js](web/glass.js) uses pointer events and `requestAnimationFrame` to animate one reusable overlay. Its smoothing accounts for elapsed time, and the animation loop stops when the pointer settles. [web/glass.css](web/glass.css) defines the reflections, frosted surfaces and opaque fallbacks. The overlay ignores pointer events and is hidden from assistive technology.

The application bundles its illustration, fonts and icons locally. The asset licenses are included for [DM Sans](web/assets/dm-sans-license.txt), [Noto Sans Bengali](web/assets/bengali-license.txt) and [Lucide](web/assets/lucide-license.txt).

### Client behavior

**On first load**, the page sets up navigation, menus and theme controls. `refresh()` loads the 14 collections in parallel, including the four report listings. `loadDay()` fetches the individual registers for today's sessions. Notifications and the dashboard are built from those results. If the roster fetch fails, the daily attendance metric becomes unavailable. A zero would imply a measured result.

**On a successful form submission**, the browser disables the submit button, awaits the write, closes the dialog, refreshes the collections and renders the active workspace again. This second use of `refresh()` updates related views. Adding a student affects the people list and the dashboard. A payment affects invoices, history, balances and summary cards.

**On a rejection**, a form that is still open shows the error and re-enables the submit control. If the write succeeded but the refresh failed, the dialog may already be closed. Reload and check the saved record before retrying. Edits made externally in SSMS are visible after a reload.

| What the user sees | Source and persistence |
|---|---|
| Student, enrollment, invoice, payment, session, attendance and exam records | SQL Server. Refreshing the live browser reads them again. |
| Search results and alerts | Filtered in memory. The bell counts today's unmarked entries, open invoices and pending scores from the loaded records. |
| Light or dark appearance | Browser preference `classledger.theme` or device preference on first visit. |
| Pointer effects | Browser preference `classledger.glass`, subject to device and accessibility settings. |
| Syllabus notes | Local key `classledger.syllabus.<batch_id>`. Demo examples are 75%, 0% and 50% for the three seeded batches. |
| Offline data | Embedded JSON in `Preview.html`. Reopening this file cannot reveal a change in a local SQL database. |

<details>
<summary><strong>Design tokens, motion and accessibility review</strong></summary>

The academic teal-to-indigo palette targets roughly 80% quiet canvas, 15% surfaces and borders, and 5% accents. The figures guide visual emphasis. The gradient is concentrated in the welcome area, primary actions and selected controls so tabular values stay legible.

| Token or component | Light | Dark |
|---|---|---|
| Canvas | `#F8FAFC` | `#0B1120` |
| Card and border | `#FFFFFF` · `#E2E8F0` | `#1E293B` · `#334155` |
| Text and secondary text | `#0F172A` · `#64748B` | `#F8FAFC` · `#94A3B8` |
| Primary gradient, 135° | `#0D9488` → `#2563EB` | `#14B8A6` → `#3B82F6` |
| Welcome banner, 135° | Primary gradient | `#134E4A` → `#1E3A8A` |
| Paid or present accent, 90° | `#059669` → `#10B981` | Same stops |
| Pending or due accent, 90° | `#D97706` → `#F59E0B` | Same stops |
| Upcoming accent, 90° | `#4F46E5` → `#7C3AED` | Same stops |

The glass layer follows a fine pointer that can hover. One animation loop updates position and stretches the highlight according to movement. The overlay has no input of its own, so the actual link, button or form field receives the click. Frosting uses browser backdrop filtering where supported. The interface keeps a solid fallback for browsers without that effect.

**Repeat the accessibility review**

1. Use only Tab, Shift+Tab, Enter and Escape to visit navigation, search, a dialog and a report. Check that focus remains visible and returns to a usable location.
2. Try both themes with the same screen open. Review muted text, button labels, focus and status text against the actual rendered background. Target at least **4.5:1** for normal text.
3. Test a narrow phone viewport. Open the drawer, inspect the stacked dashboard and scroll the wide report within its panel.
4. On a mouse or trackpad, move across controls and into a dialog. Turn off Glass motion and reload. Repeat with reduced motion and forced colors. The underlying controls must keep working.
5. Keep measured results with the tested screen, browser, width and theme. Sampled contrast results in the [verification record](docs/Verification.md) cover the stated screens and states only. They do not establish full WCAG conformance.

</details>

## DBMS laboratory guide

Open [database/06_labs.sql](database/06_labs.sql) in SSMS **after** installing the database. Use a disposable, freshly seeded copy. Select `ClassLedgerDB` and run one complete numbered section at a time. Capture the SQL, selected database and result grid or Messages pane. Lab 5 needs rights to create a temporary demonstration user and grant permissions.

| Lab | Topic | Evidence to capture on the original seed |
|---:|---|---|
| 1 | SQL Server and SSMS | Engine version, edition, `DB_NAME()` and the SSMS **Help → About** window |
| 2 | DDL | Create, alter and drop `#Lab2`. Inspect its two columns before dropping it. |
| 3 | DML | Use `OUTPUT` to show an insert, an update from 300 to 350 and a delete. The remaining amount is 200. |
| 4 | DQL | Filter September invoices with `WHERE`, `GROUP BY`, `HAVING` and `ORDER BY`. Math A totals ৳2,800.00 and Physics A totals ৳1,200.00. |
| 5 | DCL and TCL | Observe `GRANT`, `DENY` and `REVOKE` with a disposable user. In the transaction example, 550 before rollback becomes 300 after rollback. |
| 6 | Built-in functions | Five installments total ৳2,500.00 and average ৳500.00. The inclusive date calculation gives Chen 16 days in Math A. |
| 7 | Set operators | Active Math A and Physics A yield 4 IDs with `UNION`, 1 with `INTERSECT` and 2 with Math A `EXCEPT` Physics A. |
| 8 | Joins | `INNER JOIN` returns three teacher assignments. `LEFT JOIN` retains invoices that have no matching payment. |
| 9 | Nested queries | A correlated subquery compares each score with its own exam average. Asha and Chen exceed the Algebra average. |
| 10 | Views | Inspect six enrollment details, six attendance summaries, five eligible exam rows and totals for 11 invoices. |
| 11 | Triggers | A multi-row update attempts 51 out of 50. The test catches SQL error 51103 and rolls back. |
| 12 | Control structures | `IF` detects unpaid balances, `CASE` labels invoice status and `WHILE` returns outstanding balances of ৳1,500.00 for September and ৳3,000.00 for October. |

### Run each experiment

Expand any experiment for its T-SQL and the reason behind the expected result. Each block selects `ClassLedgerDB` explicitly. `GO` separates batches in SSMS. It is a client instruction and should not be passed directly to pyodbc. Keep every statement of a numbered exercise in the same query window, particularly the temporary tables and the impersonation example.

The small examples below use the installed views and triggers. The creation scripts in [database setup](#fresh-database) supply the definitions for Labs 10 and 11. For a submission that requires the definitions, capture the relevant `CREATE OR ALTER` statements as well as these results.

<details>
<summary><strong>Lab 01 · Environment</strong></summary>

SSMS and SQL Server have separate versions. Save the server result and the client About dialog together. The reproduction ran SQL Server 2022 Developer, build `16.0.4335.5`, with `ClassLedgerDB` selected. Your build can differ.

```sql
USE ClassLedgerDB;
GO
-- 01 Environment. Also capture Help > About for the SSMS client version.
SELECT SERVERPROPERTY('ProductVersion') AS EngineVersion,SERVERPROPERTY('Edition') AS Edition,DB_NAME() AS CurrentDatabase;
GO
```

</details>

<details>
<summary><strong>Lab 02 · DDL</strong></summary>

A local temporary table lives in `tempdb` and belongs to this connection. The result should contain `ID` and `Capacity`. The final DROP removes the temporary object. No permanent thirteenth project table is needed.

```sql
USE ClassLedgerDB;
GO
-- 02 DDL. Local temporary table, visible only in this session.
CREATE TABLE #Lab2 (ID INT PRIMARY KEY);
ALTER TABLE #Lab2 ADD Capacity SMALLINT CHECK(Capacity>0);
SELECT name FROM tempdb.sys.columns WHERE object_id=OBJECT_ID('tempdb..#Lab2');
DROP TABLE #Lab2;
GO
```

</details>

<details>
<summary><strong>Lab 03 · DML</strong></summary>

Read each `OUTPUT` grid. The insert adds (1, 300) and (2, 200). The update shows the old 300 and new 350. The delete returns (1, 350). The final SELECT retains only (2, 200).

```sql
USE ClassLedgerDB;
GO
-- 03 DML. Inspect the reached values after each operation.
CREATE TABLE #Lab3(ID INT PRIMARY KEY,Amount DECIMAL(10,2));
INSERT #Lab3 OUTPUT inserted.* VALUES(1,300),(2,200);
UPDATE #Lab3 SET Amount=350 OUTPUT deleted.Amount AS BeforeAmount,inserted.Amount AS AfterAmount WHERE ID=1;
DELETE #Lab3 OUTPUT deleted.* WHERE ID=1;
SELECT * FROM #Lab3;
DROP TABLE #Lab3;
GO
```

</details>

<details>
<summary><strong>Lab 04 · DQL</strong></summary>

`WHERE` selects September before grouping. `HAVING` tests the resulting groups. The ordered result is Math A, four invoices worth ৳2,800.00, followed by Physics A, two invoices worth ৳1,200.00. Math B has no issued invoice to group.

```sql
USE ClassLedgerDB;
GO
-- 04 DQL. September invoices grouped by batch, with deterministic ordering.
SELECT BatchName,COUNT(*) AS Invoices,SUM(AmountDue) AS Billed FROM dbo.vw_InvoiceBalances
WHERE BillingMonth='20260901' GROUP BY BatchName HAVING COUNT(*)>=2 ORDER BY Billed DESC,BatchName;
GO
```

</details>

<details>
<summary><strong>Lab 05 · Permissions and transactions</strong></summary>

Use a fresh query window and a disposable database. Confirm the example names are unused and run both parts. `GRANT` yields 1 and `DENY` yields 0 for the impersonated reader. `REVOKE` removes the direct permission entry, so the catalog count becomes 0. Inherited access could still exist in a different setup. The first rollback also removes the demonstration user and object. In part two, 300 is committed. The next 250 changes the sum to 550 only until rollback restores 300.

```sql
USE ClassLedgerDB;
GO
-- 05 DCL. Execute with a database administrator in a fresh session.
IF @@TRANCOUNT<>0 THROW 51200,'Start a new query window.',1;
BEGIN TRY
 BEGIN TRANSACTION;
 CREATE USER ClassLedgerLabReader WITHOUT LOGIN;
 CREATE TABLE dbo.ClassLedgerLabPermission (ID INT);
 GRANT VIEW DEFINITION ON dbo.ClassLedgerLabPermission TO ClassLedgerLabReader;
 GRANT SELECT ON dbo.ClassLedgerLabPermission TO ClassLedgerLabReader;
 EXECUTE AS USER='ClassLedgerLabReader';
 SELECT 'GRANT' AS Stage,HAS_PERMS_BY_NAME('dbo.ClassLedgerLabPermission','OBJECT','SELECT') AS CanRead;
 REVERT;
 DENY SELECT ON dbo.ClassLedgerLabPermission TO ClassLedgerLabReader;
 EXECUTE AS USER='ClassLedgerLabReader';
 SELECT 'DENY' AS Stage,HAS_PERMS_BY_NAME('dbo.ClassLedgerLabPermission','OBJECT','SELECT') AS CanRead;
 REVERT;
 REVOKE SELECT ON dbo.ClassLedgerLabPermission FROM ClassLedgerLabReader;
 SELECT COUNT(*) AS DirectSelectEntries FROM sys.database_permissions WHERE grantee_principal_id=USER_ID('ClassLedgerLabReader')
 AND major_id=OBJECT_ID('dbo.ClassLedgerLabPermission') AND permission_name='SELECT';
 ROLLBACK;
END TRY BEGIN CATCH
 IF USER_NAME()='ClassLedgerLabReader' REVERT;
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 05 TCL. Only the first amount should remain.
CREATE TABLE #Lab5(Amount DECIMAL(10,2));
BEGIN TRANSACTION;
INSERT #Lab5 VALUES(300);
COMMIT;
BEGIN TRANSACTION;
INSERT #Lab5 VALUES(250);
SELECT SUM(Amount) AS BeforeRollback FROM #Lab5;
ROLLBACK;
SELECT SUM(Amount) AS AfterRollback FROM #Lab5;
DROP TABLE #Lab5;
GO
```

</details>

<details>
<summary><strong>Lab 06 · Functions</strong></summary>

Read the count, sum, average, minimum and maximum as 5, 2,500, 500, 300 and 600. `DATEDIFF` counts boundaries. Adding one includes both 5 and 20 September, giving Chen 16 calendar days. The report date is the SQL Server date at execution time.

```sql
USE ClassLedgerDB;
GO
-- 06 Built-in functions. The original five installments total 2500.
SELECT COUNT(*) AS Payments,SUM(AmountPaid) AS Paid,AVG(AmountPaid) AS AveragePayment,
 MIN(AmountPaid) AS Smallest,MAX(AmountPaid) AS Largest FROM dbo.Payments;
SELECT StudentName,DATEDIFF(DAY,EnrollmentDate,EnrollmentEndDate)+1 AS EligibleDays
FROM dbo.vw_StudentEnrollmentDetails WHERE EnrollmentEndDate IS NOT NULL;
SELECT CONVERT(char(10),GETDATE(),23) AS ReportDate,CAST(COALESCE(SUM(AmountPaid),0) AS DECIMAL(10,2)) AS TotalPaid FROM dbo.Payments;
GO
```

</details>

<details>
<summary><strong>Lab 07 · Set operators</strong></summary>

Use student IDs so that namesakes remain distinct. Active Math A members are Asha, Bilal and Diya. Active Physics A members are Asha and Chen. The union has four members, the intersection has Asha, and Math A minus Physics A contains Bilal and Diya. Row order is unspecified.

```sql
USE ClassLedgerDB;
GO
-- 07 Set operators. Use identifiers so namesakes remain separate.
SELECT StudentID INTO #Math FROM dbo.vw_StudentEnrollmentDetails WHERE BatchName='Math A' AND EnrollmentStatus='Active';
SELECT StudentID INTO #Physics FROM dbo.vw_StudentEnrollmentDetails WHERE BatchName='Physics A' AND EnrollmentStatus='Active';
SELECT StudentID FROM #Math UNION SELECT StudentID FROM #Physics;
SELECT StudentID FROM #Math INTERSECT SELECT StudentID FROM #Physics;
SELECT StudentID FROM #Math EXCEPT SELECT StudentID FROM #Physics;
DROP TABLE #Math,#Physics;
GO
```

</details>

<details>
<summary><strong>Lab 08 · Joins</strong></summary>

Rina Das teaches Math A and Math B. Omar Malik teaches Physics A. The invoice join returns 12 rows from 11 invoices. Seven invoices have no receipt, including two settled zero-fee invoices. One invoice appears twice. A null payment ID alone does not establish debt.

```sql
USE ClassLedgerDB;
GO
-- 08 Inner join for teacher assignments; left join retains unpaid invoices.
SELECT b.BatchName,t.TeacherName FROM dbo.Batches b INNER JOIN dbo.Teachers t ON t.TeacherID=b.TeacherID;
SELECT i.InvoiceID,i.AmountDue,p.PaymentID,p.AmountPaid FROM dbo.FeeInvoices i LEFT JOIN dbo.Payments p ON p.InvoiceID=i.InvoiceID;
GO
```

</details>

<details>
<summary><strong>Lab 09 · Correlated subquery</strong></summary>

The inner query is scoped to the current exam. Algebra has an average of 28.33, so Asha at 40 and Chen at 45 qualify. Mechanics has only Asha's 64 recorded. It equals the mean, and the strict greater-than comparison excludes it.

```sql
USE ClassLedgerDB;
GO
-- 09 Nested queries. Compare scores within the same assessment.
SELECT r.StudentName,r.ExamName,r.MarksObtained FROM dbo.vw_ExamResultDetails r
WHERE r.MarksObtained>(SELECT AVG(m.MarksObtained) FROM dbo.Results m WHERE m.ExamID=r.ExamID);
GO
```

</details>

<details>
<summary><strong>Lab 10 · Views</strong></summary>

The four queries produce 6 enrollment rows, 6 summaries, 5 eligible exam rows and one total row for 11 invoices. Check 7,000 billed, 2,500 paid and 4,500 outstanding. Inspect Diya's missing mark and Chen's pending score. The view definitions are in [03_views.sql](database/03_views.sql).

```sql
USE ClassLedgerDB;
GO
-- 10 Views. Distinguish missing marks from zeros; confirm issued bills are counted once.
SELECT * FROM dbo.vw_StudentEnrollmentDetails;
SELECT * FROM dbo.vw_AttendanceSummary;
SELECT * FROM dbo.vw_ExamResultDetails;
SELECT COUNT(*) AS Invoices,SUM(AmountDue) AS Billed,SUM(TotalPaid) AS Paid,SUM(Balance) AS Balance FROM dbo.vw_InvoiceBalances;
GO
```

</details>

<details>
<summary><strong>Lab 11 · Set-based trigger</strong></summary>

Start in a fresh query window with no open transaction. One statement targets the Algebra results and attempts to change the existing zero to 51. Expected error `51103` is caught and returned in a result grid. Error `51201` means the expected protection was not observed. Confirm Bilal still has zero afterward. See the [trigger definitions](database/04_integrity.sql).

```sql
USE ClassLedgerDB;
GO
-- 11 Triggers. Attempt an invalid multi-row score update, roll back even on unexpected acceptance.
IF @@TRANCOUNT<>0 THROW 51200,'Start a new query window.',1;
BEGIN TRY
 BEGIN TRANSACTION;
 UPDATE r SET MarksObtained=CASE WHEN r.MarksObtained=0 THEN 51 ELSE r.MarksObtained END
 FROM dbo.Results r JOIN dbo.Exams x ON x.ExamID=r.ExamID WHERE x.ExamName='Algebra quiz' AND x.TotalMarks=50;
 ROLLBACK;
 THROW 51201,'Expected seed Algebra quiz and error 51103.',1;
END TRY BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>51103 THROW;
 SELECT ERROR_NUMBER() AS ExpectedError,ERROR_MESSAGE() AS Message;
END CATCH;
GO
```

</details>

<details>
<summary><strong>Lab 12 · Control structures</strong></summary>

Inspect Messages for the outstanding-invoices notice and the result grids for 11 status labels and two month totals. `IF` tests a condition, `CASE` produces a value for each row and `WHILE` advances one month at a time. The grouped [reconciliation query](#reconcile-the-seed-in-ssms) is simpler for a routine report.

```sql
USE ClassLedgerDB;
GO
-- 12 Control structures. Use a fixed two-month loop for a reproducible lab.
IF EXISTS(SELECT 1 FROM dbo.vw_InvoiceBalances WHERE Balance>0) PRINT 'Outstanding invoices exist';
SELECT InvoiceID,CASE WHEN Balance=0 THEN 'Settled' WHEN TotalPaid=0 THEN 'Unpaid' ELSE 'Partially paid' END AS PaymentStatus FROM dbo.vw_InvoiceBalances;
DECLARE @month DATE='20260901';
WHILE @month<'20261101'
BEGIN
 SELECT @month AS BillingMonth,SUM(Balance) AS Balance FROM dbo.vw_InvoiceBalances WHERE BillingMonth=@month;
 SET @month=DATEADD(MONTH,1,@month);
END;
GO
```

</details>

**After the exercises**, rerun [00_record_counts.sql](tests/sql/00_record_counts.sql) and compare the rows and totals with the original. Capture the lab number, the purpose, the selected statements, the result or expected error, and one sentence explaining the outcome. For DCL, include the cleanup evidence. For TCL and triggers, include the state after rollback.

## Verification and troubleshooting

### Reconcile the seed in SSMS

The following read-only query groups invoices by their billing month. The **Paid** column shows amounts applied to those invoices, even if an installment arrived in a different month. The dashboard collection card groups by payment date.

```sql
USE ClassLedgerDB;
GO

SELECT BillingMonth,
       COUNT(*)       AS InvoiceCount,
       SUM(AmountDue) AS Billed,
       SUM(TotalPaid) AS Paid,
       SUM(Balance)   AS Outstanding
FROM dbo.vw_InvoiceBalances
GROUP BY BillingMonth
ORDER BY BillingMonth;
```

| Billing month | Invoices | Billed (BDT) | Paid (BDT) | Outstanding (BDT) |
|---|---:|---:|---:|---:|
| 2026-09-01 | 6 | 4,000.00 | 2,500.00 | 1,500.00 |
| 2026-10-01 | 5 | 3,000.00 | 0.00 | 3,000.00 |
| **All months** | **11** | **7,000.00** | **2,500.00** | **4,500.00** |

The final row is the sum of the two result rows. The counts and amounts above are a reference for a fresh seed. Preserve your own baseline when upgrading.

### Practice scenario

**This exercise commits fictional records.** Use a separate SQL Server instance with a newly installed `ClassLedgerDB` and the original seed. Stop any other local Flask server that uses the example port. Check the instance in the connection string before you launch Flask. The health endpoint checks the database name only. Matching counts alone cannot prove that an instance is disposable.

**Goal.** Follow Mira Rahman from admission to one class, one invoice and one exam. Use one seat in English A, a standard fee of ৳900.00 and an agreement of ৳800.00. The practice script retrieves IDs from the server so the example does not depend on a particular identity sequence.

| Step | Expected success | Negative case and expected outcome |
|---|---|---|
| Create a guardian, student, teacher, subject and batch | Each insert returns 201. PATCH of the student's phone returns 200. A filtered GET shows the new phone. | Blank student name → 400 |
| Enroll Mira | One occupied seat in English A | Repeat Mira → 409 `duplicate_enrollment`. Add Asha → 409 `batch_full`. |
| Schedule a 09:00–10:00 lesson | 201 on 2 November 2026 | Equal start and end → 400. Repeat the same start → 409. |
| Submit the register | A single Late mark is accepted. The attendance report gives 100%. | Submit Mira and an unrelated Math A enrollment together → 422. GET must still show Mira unmarked. Reposting after a valid save → 409. |
| Issue the November invoice | Charge ৳800.00 | October predates membership → 422. Duplicate November invoice → 409. |
| Post installments | ৳300.00 leaves ৳500.00. Then ৳499.99 leaves ৳0.01. Finally ৳0.01 settles the invoice. | Try ৳500.01 immediately after the first installment → 409. The balance must remain ৳500.00. |
| Score Grammar out of 50 | 40.00 is recorded as 80% | A score of 51 and a wrong-batch enrollment each return 422. The score stays pending until a valid submission. Duplicate → 409. |

<details>
<summary><strong>Run all 43 HTTP checks</strong> · Python 3.12 client, no extra packages</summary>

Save this block as `practice.py` in a temporary folder. Start the local app against **only the disposable copy**. In a second terminal, from the folder containing the file, run `py -3.12 practice.py --practice`. The default API address is `http://127.0.0.1:5000/api/`. If you intentionally chose another local port, edit `BASE` to match it.

Each successful write is a separate transaction. The script stops at the first unexpected result. If it stops midway, keep the output for diagnosis. Restore the isolated practice copy to its clean baseline before repeating the scenario. Never use a delete or reseed operation on a working ledger to make this example pass.

```python
import json
import sys
from urllib.error import HTTPError
from urllib.request import Request, urlopen

if sys.argv[1:] != ["--practice"]:
    sys.exit("Use --practice only with a disposable seeded instance.")
BASE = "http://127.0.0.1:5000/api/"

def call(path, data=None, expect=None, method=None, code=None):
    method = method or ("GET" if data is None else "POST")
    expected = expect or (201 if method == "POST" else 200)
    body = None if data is None else json.dumps(data).encode()
    req = Request(BASE + path, data=body, method=method,
                  headers={"Content-Type": "application/json"})
    try:
        response = urlopen(req, timeout=15)
    except HTTPError as error:
        response = error
    with response:
        result = json.load(response)
        print(method, path, response.status, result.get("code", ""))
        if response.status != expected or (code and result.get("code") != code):
            raise RuntimeError(result)
        return result

def check(actual, expected):
    if actual != expected:
        raise RuntimeError((actual, expected))

check(call("health")["database"], "ClassLedgerDB")
check(len(call("students")["students"]), 4)
check(len(call("invoices")["invoices"]), 11)
check(len(call("payments")["payments"]), 5)
asha = next(e for e in call("enrollments")["enrollments"]
            if e["student_name"] == "Asha Shah" and e["batch_name"] == "Math A")

guardian = call("guardians", {"guardian_name": "Nadia Rahman", "phone": "5550100"})
student = dict(student_name="Mira Rahman", admission_date="2026-11-01",
               guardian_id=guardian["guardian"]["guardian_id"])
call("students", dict(student, student_name=" "), 400, code="validation_error")
sid = call("students", student)["student"]["student_id"]
call(f"students/{sid}", {"phone": "5550101"}, method="PATCH")
check(call("students?q=Mira")["students"][0]["phone"], "5550101")
teacher = call("teachers", dict(teacher_name="Rumi Khan", phone="5550102",
                                joining_date="2026-10-01"))["teacher"]
subject = call("subjects", {"subject_name": "English"})["subject"]
batch = dict(batch_name="English A", teacher_id=teacher["teacher_id"],
             subject_id=subject["subject_id"], academic_level="Secondary",
             capacity=1, monthly_fee="900.00")
bid = call("batches", batch)["batch"]["batch_id"]
entry = dict(student_id=sid, batch_id=bid, enrollment_date="2026-11-01",
             agreed_monthly_fee="800.00")
eid = call("enrollments", entry)["enrollment"]["enrollment_id"]
call("enrollments", entry, 409, code="duplicate_enrollment")
call("enrollments", dict(entry, student_id=asha["student_id"]), 409, code="batch_full")

lesson = dict(batch_id=bid, session_date="2026-11-02",
              start_time="09:00", end_time="10:00")
call("sessions", dict(lesson, end_time="09:00"), 400, code="invalid_time_range")
session = call("sessions", lesson)["session"]["session_id"]
call("sessions", lesson, 409, code="duplicate_session")
register = f"sessions/{session}/attendance"
mark = dict(enrollment_id=eid, attendance_status="Late")
foreign = dict(mark, enrollment_id=asha["enrollment_id"])
call(register, {"records": [mark, foreign]}, 422, code="ineligible_enrollment")
check(call(register)["records"][0]["attendance_status"], None)
check(call(register, {"records": [mark]})["inserted_count"], 1)
call(register, {"records": [mark]}, 409, code="duplicate_attendance")
report = call("reports/attendance")["attendance"]
check(next(x["attendance_percent"] for x in report if x["enrollment_id"] == eid), 100)

bill = dict(enrollment_id=eid, billing_month="2026-11-01", due_date="2026-11-30")
call("invoices", dict(bill, billing_month="2026-10-01"), 422, code="billing_period")
invoice = call("invoices", bill)["invoice"]
check(invoice["amount_due"], "800.00")
iid = invoice["invoice_id"]
call("invoices", bill, 409, code="duplicate_invoice")
for amount, status, remaining in [("300.00", 201, "500.00"), ("500.01", 409, "500.00"),
                                  ("499.99", 201, "0.01"), ("0.01", 201, "0.00")]:
    payment = dict(amount_paid=amount, payment_date="2026-11-03", payment_method="Cash")
    call(f"invoices/{iid}/payments", payment, status,
         code="overpayment" if status == 409 else None)
    rows = call("invoices")["invoices"]
    check(next(r["balance"] for r in rows if r["invoice_id"] == iid), remaining)

exam = dict(batch_id=bid, exam_name="Grammar", exam_date="2026-11-04", total_marks="50")
xid = call("exams", exam)["exam"]["exam_id"]
scores = f"exams/{xid}/results"
score = dict(enrollment_id=eid, marks_obtained="40")
call(scores, {"records": [dict(score, marks_obtained="51")]}, 422, code="invalid_marks")
call(scores, {"records": [dict(score, enrollment_id=asha["enrollment_id"])]},
     422, code="ineligible_enrollment")
check(call(scores)["records"][0]["marks_obtained"], None)
check(call(scores, {"records": [score]})["inserted_count"], 1)
call(scores, {"records": [score]}, 409, code="duplicate_result")
check(call(scores)["records"][0]["marks_obtained"], "40.00")
check(len(call("payments")["payments"]), 8)
print("Practice scenario complete.")
```

Expected final line — `Practice scenario complete.` The status totals are 16 × 200, 14 × 201, 2 × 400, 7 × 409 and 4 × 422. A rejected request is a successful check when both its error and the resulting database state match the case.

</details>

<details>
<summary><strong>Verify the new records in SSMS and the browser</strong></summary>

Run this read-only query on the practice copy after the exercise.

```sql
SELECT e.StudentName, e.BatchName, e.AgreedMonthlyFee,
       a.EligibleSessions, a.LateCount, a.MissingMarks, a.AttendancePercent
FROM dbo.vw_StudentEnrollmentDetails AS e
JOIN dbo.vw_AttendanceSummary AS a ON a.EnrollmentID = e.EnrollmentID
WHERE e.StudentName = N'Mira Rahman' AND e.BatchName = N'English A';

SELECT BillingMonth, AmountDue, PaymentCount, TotalPaid, Balance, PaymentStatus
FROM dbo.vw_InvoiceBalances
WHERE StudentName = N'Mira Rahman' AND BatchName = N'English A';

SELECT ExamName, MarksObtained, TotalMarks, ScorePercent, ResultStatus
FROM dbo.vw_ExamResultDetails
WHERE StudentName = N'Mira Rahman' AND BatchName = N'English A';
```

| Check | Expected result |
|---|---|
| First grid | Mira, English A, 800.00 agreed, 1 eligible session, 1 late, 0 missing, 100.00% |
| Second grid | 2026-11-01, 800.00 due, 3 payments, 800.00 received, 0.00 balance, Settled |
| Third grid | Grammar, 40.00 of 50.00, 80.00%, Recorded |
| [Counts](tests/sql/00_record_counts.sql) | 66 business rows. One additional row in each of 11 tables and three new payments. The phone edit changes an existing row. |
| [Reconciliation](#reconcile-the-seed-in-ssms) | 12 invoices. ৳7,800.00 issued, ৳3,300.00 received, ৳4,500.00 still outstanding. |

Reload the live browser. Search **Students** for Mira, open **Batches** to check English A at 1/1, then inspect **Attendance summary**, **Invoices**, **Payment history** and **Exam results**. Mira's settled bill should be absent from **Outstanding fees**. The offline snapshot stays at 52 rows.

</details>

### What was verified

A reproducibility run for this guide used an isolated SQL Server 2022 Developer instance, build `16.0.4335.5`, Python 3.12, pyodbc 5.2.0, Microsoft ODBC Driver 18 and the packaged Flask application. The test server used a separate loopback port. Only the client port differed in the example above.

| Evidence | Observed result |
|---|---|
| Installation and inventory | Scripts 00–05 ran. All ten expected object counts in the schema check matched. The original data contained 52 rows across 12 tables. |
| Lab reproduction | The 12 sections of [06_labs.sql](database/06_labs.sql) ran through a SQL Server connection with batches separated at `GO`. The DCL and TCL checks returned the expected values. The score trigger produced 51103. |
| Seed API reads | All 21 GETs returned 200. These covered 14 collections, three class registers, two exam registers, health and a Shah search. All 19 responses embedded in the preview matched the fresh API data on the run date. Time-dependent overdue flags can differ on other dates. |
| Payment precision spot check | A trial ৳499.99 installment against Bilal's ৳500.00 balance left ৳0.01. Rolling back restored the five original payments and ৳2,500.00 total. A rollback can leave a gap in identity numbers. |
| Integrated practice run | The 43 HTTP requests above produced the listed statuses. SQL Server showed 66 rows, no change to the September and October balances, and the settled November invoice. |
| Browser and API | Chromium opened the live data in a 1,366-pixel light viewport and a 390-pixel dark viewport. The dashboard connected. Nine list and report screens showed the expected counts and records without page errors or failed HTTP responses in that run. |
| Documentation | The catalog and table definitions supply the dictionary. The SQL, ERD and README describe the same 12 tables and 13 FK relationships. The three inline diagrams were rendered for review. |

**Scope of the evidence.** These results cover a disposable development environment. A separate [verification record](docs/Verification.md) describes earlier migration, restore, visual and accessibility tests. The Windows installation commands and SSMS GUI steps need to be checked on the target computer. The practice test uses serial requests. It does not certify every concurrent transaction, arbitrary direct SQL updates or complete accessibility compliance.

### Practical checks

Use an isolated installation for any write test. Start each independent case from a known baseline.

| Try this | Expected behavior |
|---|---|
| Submit a student linked to an existing guardian, then submit a blank name. | The first request returns 201. The blank name returns 400. |
| Enroll Asha in Math A again. Try enrolling another eligible student in a full batch. | Each request returns 409. No extra seat is taken. |
| Create a session with the end time before the start time. Repeat an existing start in the same batch on the same date. | Invalid times return 400. Duplicate starts return 409. |
| Send a register containing one valid pending mark and an enrollment from another batch. | The request returns 422. Reopen the register and verify the valid mark was rolled back too. |
| Score an eligible pending exam above its maximum. | The request returns 422. The result stays pending. |
| Pay ৳200.00 against Bilal's ৳500.00 balance, then attempt another ৳301.00. | The first payment reduces the balance to ৳300.00. The second should return 409 and leave the balance unchanged. |

See the [verification record](docs/Verification.md) for checks already performed and their environments. The [test guide](tests/README.md) explains how to reproduce the read-only schema checks and the isolated migration scenarios. The migration test runner creates databases and requires empty, disposable SQL Server instances.

### Common setup problems

| Symptom | What to check |
|---|---|
| The Save button is disabled. | `Preview.html` is the read-only edition. Start Flask and open the local URL. |
| The browser cannot connect to port 5000. | Keep the Flask terminal open, check its startup messages and use the address it prints. |
| ODBC reports a missing driver. | Run `.\.venv\Scripts\python.exe -c "import pyodbc; print(pyodbc.drivers())"` and confirm the driver name matches the connection string. |
| `/api/health` returns 503. | Check the environment variable in the terminal that launched Flask, SQL Server service, instance, database name, access rights and certificate settings. |
| Health succeeds but a page fails to load. | Run the schema checks. Verify the end-date column and scripts 03–05 on the same instance. |
| No classes appear today or the monthly total is zero. | The live dashboard follows the Dhaka calendar. The sample sessions are in September 2026. Search Sessions or use the offline preview. |
| Motion is unavailable. | Check the pointer device, operating-system accessibility preferences and **Admin → Glass motion**. |

## Current limits

- **Scope.** One trusted operator runs the app locally. The Admin pill identifies the workspace. There is no account system, multi-branch support or online payment gateway.
- **Enrollment.** The current procedure checks student existence, batch status and capacity. It still permits an inactive or graduated student and an enrollment before admission. The unique student–batch pair also prevents a second enrollment in the same batch after withdrawal.
- **Attendance reporting.** `MissingMarks` belongs to the individual enrollment. `IncompleteRegisters` counts eligible sessions where someone is missing a mark. The API currently derives `is_provisional` from the session-level value, so a fully marked student can still appear provisional.
- **Corrections.** The register API inserts pending attendance and exam records. Existing marks are read-only in the interface. The five master resources support edits. There is no hard-delete workflow.
- **Scheduling.** The database rejects an identical batch, date and start time. It does not detect every possible overlap between two different time ranges.
- **Financial use.** This is a classroom ledger. Additional precision and payment-integrity checks remain in the [correction plan](PROJECT_INSTRUCTIONS.md#approved-correction-sequence).

### Correction roadmap

The [project instructions](PROJECT_INSTRUCTIONS.md#approved-correction-sequence) use **Plan → Implement → Test → Review → Approve → Next phase**. The table distinguishes work already packaged from the checks still needed. Test examples in this guide do not close an audit group by themselves.

| Group | State | Acceptance evidence |
|---|---|---|
| 1 · Schema and migration | Included | One end-date definition across the dictionary, ERD, table checks and migration. Preserve historical rows, detect conflicting evidence, roll back failure and repeat safely. |
| 2 · Billing integrity | Pending review | Repeat precision checks at boundary values, concurrent attempts and direct database writes. Compare payment rows and balances after failures. |
| 3 · Enrollment and history | Pending | Reject inactive or graduated students and pre-admission dates. Retest active capacity, duplicate membership and edits to parents with dependent history. Review trigger and procedure responsibilities. |
| 4 · Attendance | Pending | Keep register completeness separate from the student's own missing marks. Asha and Bilal should remain individually complete while Diya is missing. |
| 5 · Corrections | Pending | Define controlled changes to existing marks and scores. Preserve keys, eligibility, maximum marks and rollback. |
| 6 · BDT and frontend | Current UI uses BDT. Full review pending. | Compare all forms, lists, receipts in payment history and reports with exact SQL amounts in both themes. |
| 7 · Release checks | Pending | Repeat the agreed regression set against a fresh installation and a migrated copy. Verify source, documentation, preview and evidence together. |

### Presentation and viva

Use the original seed for this demonstration. Keep a separate practice copy for any write test. If the local SQL Server is unavailable, show the offline screens and clearly identify them as a snapshot.

| Time | Show | Point to explain |
|---|---|---|
| 0:00–0:45 | Dashboard and the management problem | One enrollment connects teaching, finance and assessment. The dashboard uses the relevant dates for each metric. |
| 0:45–1:35 | ERD, guardian and student records | Two Shah siblings share a contact. Asha has two enrollment histories. Identify a foreign key and one composite key. |
| 1:35–2:25 | Math A roster, 20 and 21 September | The inclusive end date keeps Chen's quiz valid. Diya is pending. Explain the individual versus register-level warning. |
| 2:25–3:25 | Invoices, payment history and SSMS | Follow Asha's two installments and Bilal's discount. Reconcile 7,000 − 2,500 = 4,500 BDT and explain why grouping payments comes first. |
| 3:25–4:15 | Exam results and Lab 9 | Contrast a zero with a missing result. Show why the correlated average belongs to each exam. |
| 4:15–5:15 | Lab 11 or the mixed-register test | Point out the protected rule, the expected rejection and the unchanged values after rollback. |
| 5:15–6:00 | Architecture and interface | Follow a browser action through Flask and SQL Server. Switch theme, show the mobile layout, identify a browser-only preference and acknowledge the next correction. |

<details>
<summary><strong>Questions worth preparing</strong></summary>

**Why keep a separate Enrollments table?** A student can attend many batches and a batch can teach many students. The relationship has its own dates, status and fee. A student ID alone cannot tell us which agreement a payment belongs to.

**What can a foreign key miss?** A session ID and an enrollment ID can both exist while belonging to different batches. The trigger compares the referenced rows and the event date.

**Why does a register need a left join?** The eligible roster exists before marks are recorded. Joining from the eligible enrollments preserves the people whose marks are missing.

**How does the application demonstrate ACID?** A mixed register rolls back together for atomicity. Constraints and validation preserve consistency. Parent locks coordinate concurrent decisions for isolation. A committed result can be read again from a new connection after refreshing Flask. SQL Server manages durability through its transaction log.

**Why use both a procedure and a trigger?** The procedure coordinates the supported workflow and can return a helpful outcome. The trigger checks the resulting data even when a statement comes from another SQL client. Their responsibilities overlap on selected rules. Reviews should verify what would be lost before removing either protection.

**Why can the dashboard show zero collections while the database contains payments?** The KPI filters by the current payment month in Dhaka. The invoice report groups by billing month. The offline dashboard uses the September fixture.

**How would you show that a change really persisted?** Capture the HTTP status and returned key, query the matching row in a separate SSMS connection and reload the live page. A success message on its own is insufficient evidence.

**What should be kept out of Git?** Connection strings, credentials, database backups, private verified-date inputs, real student data, local virtual environments and temporary test output. Use the fictional dataset for screenshots and submissions.

</details>

## Repository guide

```text
ClassLedger/
├── README.md
├── Preview.html                    Offline demonstration
├── requirements.txt                Python dependencies
├── PROJECT_INSTRUCTIONS.md         Scope and review workflow
├── database/
│   ├── 00_database.sql … 05_workflows.sql
│   ├── 06_labs.sql                 Twelve laboratory exercises
│   └── migrations/
│       └── 001_add_enrollment_end_date.sql
├── backend/
│   ├── app.py                      HTTP routes and database transactions
│   └── model.py                    Validation and read queries
├── web/
│   ├── index.html                  Page shell and dashboard template
│   ├── app.js, dashboard.js        Forms, records and dashboard behavior
│   ├── style.css                   Themes and responsive layout
│   ├── glass.css, glass.js         Optional pointer effects
│   └── assets/                     Local fonts, icons and illustration
├── tests/
│   ├── README.md                   Test environments and expected behaviors
│   ├── sql/                        Record counts and schema inventory
│   └── group1_migration.py          Disposable migration scenarios
└── docs/
    ├── Planning-baseline.md        PRD, TRD and data dictionary
    ├── Design-and-demo.md          Relational design and presentation guide
    ├── Verification.md             Recorded test results and limitations
    ├── diagrams/                   Mermaid sources and rendered PNGs
    ├── Overview.png                Dashboard preview
    └── ui/                         Screenshots and motion walkthrough
```

For a project defense, start with the [requirements](docs/Planning-baseline.md), follow one enrollment through the [relational model](docs/Design-and-demo.md), and reconcile the invoice totals in SSMS before showing the browser. See the [short presentation sequence](docs/Design-and-demo.md#presentation-sequence-about-six-minutes) and [viva questions](#presentation-and-viva).

[Back to the guide](#how-to-use-this-guide)
ystem

ClassLedger helps a small coaching center in Bangladesh manage students, class schedules, attendance, tuition and exam results. A staff member can open a class register, see who was eligible on that date, record attendance and follow the same enrollment through to its invoices and results.

This is a **DBMS semester project** built with **SQL Server, Flask, pyodbc and vanilla JavaScript**. It connects 12 laboratory experiments to a working application for a single local operator.

[Try the demo](#try-the-demo) · [Install](#installation) · [Architecture](#system-architecture) · [ER diagram](#entity-relationship-diagram) · [SQL logic](#database-logic) · [API](#flask-api) · [Interface](#using-the-dashboard) · [12 labs](#dbms-laboratory-guide) · [Verification](#verification-and-troubleshooting) · [Limits](#current-limits)

[![ClassLedger dashboard showing the daily schedule, four summary cards, batch occupancy, syllabus progress and fee status](docs/Overview.png)](docs/Overview.png)

[Dark dashboard](docs/ui/dashboard-dark.png) · [Mobile layout](docs/ui/mobile.png) · [Liquid Glass walkthrough · 29 seconds](docs/ui/glass-motion.mp4) · [Full database diagram](docs/diagrams/preview/erd.png)

## Try the demo

Download the repository using **Code → Download ZIP**, extract it and double-click [Preview.html](Preview.html). Open the downloaded file in a browser. GitHub's file viewer displays the HTML source.

| Mode | How to open it | Where the records come from | Can it save records? |
|---|---|---|---|
| Offline preview | Double-click `Preview.html` | An embedded snapshot of 52 fictional records and the corresponding API results | No. You can navigate, search and inspect forms. |
| Local application | Start Flask and open `http://127.0.0.1:5000/` | Your SQL Server database, `ClassLedgerDB` | Yes. Each successful write updates the database. |

### A five-minute tour

1. **Students** — Search for `Shah`. Asha and Diya have different student records and share one guardian.
2. **Batches & Schedules** — Compare Math A, Math B and Physics A. Their active seat counts are **3/3**, **0/4** and **2/4**.
3. **Attendance** — Open the Math A register for 21 September 2026. Diya is unmarked. Chen's Math A enrollment ended the previous day, so his name is absent from this roster.
4. **Fee Management** — Filter invoices by `2026-09`. Compare Asha's settled Math A charge, Bilal's partial payment and Diya's zero-fee invoice.
5. **Exams & Results** — Open **Exam results**. Bilal has a recorded zero in Algebra. Chen has a pending Mechanics score. The distinction matters when computing an average.

All figures in this tour refer to the original seed. Local edits change the results. The [dashboard guide](#using-the-dashboard) explains why the live app can show a different day or month.

## Installation

### Requirements

| Component | Version or role |
|---|---|
| Microsoft SQL Server | SQL Server 2022 Developer was used for the recorded database tests. The scripts use T-SQL, including `CREATE OR ALTER`. |
| SQL Server Management Studio (SSMS) | Run setup scripts, inspect tables and capture laboratory evidence. |
| Python | 3.12 is the documented setup. The commands below use the Windows Python launcher. |
| Microsoft ODBC Driver 18 for SQL Server | Install the system driver separately. The Python package uses it to connect to SQL Server. |
| Flask and pyodbc | `Flask==3.1.2` and `pyodbc==5.2.0` are pinned in [requirements.txt](requirements.txt). |
| Browser and editor | Use a modern browser. VS Code is convenient for editing. The web interface needs no Node.js build or external CDN. |

Start the SQL Server service and connect through SSMS. Note the **server and instance name** you used. Open the extracted folder that contains `README.md`, `backend/` and `database/`.

**Choose one database path.** A fresh installation creates a classroom dataset. An upgrade keeps your own records. If the current schema and database objects are already installed and you only need the Liquid Glass interface, back up your project folder, replace `web/` and `Preview.html` together, and hard-refresh the browser. The visual update needs no SQL changes.

### Fresh database

Use an instance where `ClassLedgerDB` does not yet exist. In SSMS open and execute each **whole file** in order. Check **Messages** after each file and stop on errors. After step 1, confirm the database is online.

| Order | File | What it creates |
|---|---|---|
| 1 | [00_database.sql](database/00_database.sql) | `ClassLedgerDB` |
| 2 | [01_tables.sql](database/01_tables.sql) | 12 tables, keys, defaults and constraints, including `EnrollmentEndDate` |
| 3 | [02_seed.sql](database/02_seed.sql) | 52 fictional rows for the demo and labs. Run once against empty tables. |
| 4 | [03_views.sql](database/03_views.sql) | Four reporting views |
| 5 | [04_integrity.sql](database/04_integrity.sql) | Eight set-based triggers |
| 6 | [05_workflows.sql](database/05_workflows.sql) | Enrollment, invoice and payment procedures |

Select **ClassLedgerDB** and run [00_record_counts.sql](tests/sql/00_record_counts.sql) followed by [01_schema_checks.sql](tests/sql/01_schema_checks.sql). Compare with the [expected results](#verification-and-troubleshooting).

The fresh schema includes migration 001. The separate [laboratory script](database/06_labs.sql) is for practice after setup. It is unnecessary for starting the app.

### Existing database upgrade

**Skip scripts 00, 01 and 02.** On a compatible earlier installation, run migration 001 **before** scripts 03–05. Those files depend on `EnrollmentEndDate`. Open the instructions below before making changes.

<details>
<summary><strong>Backup, migration, reconciliation and recovery in SSMS</strong></summary>

Migration 001 handles the enrollment end date in the existing 12-table design. Compare any other local schema changes with [01_tables.sql](database/01_tables.sql) first.

1. Stop Flask and pause all writes. Confirm the server and database. Right-click **ClassLedgerDB → Tasks → Back Up**. Choose a **Full**, **Copy-only** backup to a new file. Enable checksum and backup verification. Confirm the SQL Server service can write to the destination.
2. Use **Restore Database → Device** to rehearse recovery on a separate instance. Restore under the name `ClassLedgerDB` on that isolated instance. Check the destination and file paths before proceeding. Rehearse the following upgrade there first.
3. In a fresh SSMS query window select `ClassLedgerDB`. Run [00_record_counts.sql](tests/sql/00_record_counts.sql). Save the original counts, enrollment fields, IDs and financial totals privately.
4. Run [001_add_enrollment_end_date.sql](database/migrations/001_add_enrollment_end_date.sql) as one batch with implicit transactions off and no open transaction. Leave the verified input block empty on the first run. The migration checks for the column before adding it and takes an exclusive enrollment lock while validating history.
5. Continue only after **Migration 001 complete**. On failure, the migration rolls back its schema, date and constraint changes together. Use the result grid and the table below to investigate.
6. Run [03_views.sql](database/03_views.sql), [04_integrity.sql](database/04_integrity.sql) and [05_workflows.sql](database/05_workflows.sql) in that order. Check each file separately.
7. Repeat [00_record_counts.sql](tests/sql/00_record_counts.sql). Compare with **your saved baseline**. Original values and totals must match. `EndDateBytes` should be 3. Run [01_schema_checks.sql](tests/sql/01_schema_checks.sql). Confirm the status/date constraint has `is_disabled = 0` and `is_not_trusted = 0`. Review any extra custom checks.
8. Repeat the migration with empty input. Expect `ColumnAdded = 0` and `VerifiedDatesApplied = 0`. Confirm the dates below before restarting Flask. Retain the backup until you finish verification.

```sql
SELECT EnrollmentID, StudentID, BatchID, EnrollmentDate,
       EnrollmentStatus, EnrollmentEndDate
FROM dbo.Enrollments
ORDER BY EnrollmentID;
```

| SQL error | What to check |
|---|---|
| 51301 or 51302 | Table inventory, permissions, column types and nullability |
| 51303 | Confirm that the enrollment, student, batch and any existing date match the source record. |
| 51304 | Review the reported enrollment and any conflict with attendance, results or billing history. |
| 51305 | Compare the existing named status/date constraint with the packaged definition. |

For a missing end date, make a **private copy** of the migration. Between the verified input markers supply one row for each affected enrollment, using IDs and dates confirmed from original records. This example applies **only to the disposable closed-enrollment test fixture**.

```sql
INSERT @VerifiedDates (EnrollmentID, StudentID, BatchID, EndDate)
VALUES (2, 2, 1, '20260920'), (3, 3, 1, '20260919');
```

Rerun the entire private copy. Never infer an end date from a student's last class or invoice. If the evidence is missing, leave the upgrade pending. If a later installation script fails, keep writes paused. Resolve the failure or restore the verified backup to an isolated instance and compare its data before arranging recovery. Keep private scripts, backups and result grids out of Git.

</details>

### Start Flask on Windows

Open PowerShell at the repository root. Replace `YOUR_SERVER_INSTANCE` with the instance name that worked in SSMS. For a local named instance it may look like `localhost\SQLEXPRESS`.

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt

$env:CLASSLEDGER_CONNECTION_STRING = 'DRIVER={ODBC Driver 18 for SQL Server};SERVER=YOUR_SERVER_INSTANCE;DATABASE=ClassLedgerDB;Trusted_Connection=yes;Encrypt=yes;TrustServerCertificate=no;'

.\.venv\Scripts\python.exe -m flask --app backend.app run --host 127.0.0.1 --port 5000
```

Keep this terminal open. Open [the health endpoint](http://127.0.0.1:5000/api/health) and expect HTTP 200 with the following values.

```json
{
  "database": "ClassLedgerDB",
  "status": "ok"
}
```

Now open [the dashboard](http://127.0.0.1:5000/). The health endpoint verifies the connection and database name. The SSMS checks verify the schema. Press **Ctrl+C** in the server terminal to stop Flask.

- Set the environment variable again when starting a new PowerShell session. You can reuse the virtual environment.
- The example uses Windows authentication. For SQL authentication, replace `Trusted_Connection=yes` with private `UID` and `PWD` settings. Keep credentials outside the repository.
- Use a trusted server certificate. A known local development instance with a self-signed certificate can use `TrustServerCertificate=yes` for testing. This bypasses server certificate validation.
- Use separate setup and runtime permissions. The app is designed for a trusted local operator. Keep Flask bound to loopback.

## System architecture

ClassLedger uses three tiers. The browser presents records, Flask coordinates requests, and SQL Server stores facts and enforces relational rules. Flask serves the page, assets and JSON API from the same origin.

```mermaid
flowchart TB
    UI["Browser · HTML5, CSS3 and vanilla JavaScript"]
    API["Flask · backend/app.py"]
    Rules["backend/model.py · allowed fields, types and read queries"]
    ODBC["pyodbc · ODBC Driver 18"]
    DB[("SQL Server · ClassLedgerDB")]
    SSMS["SSMS · installation and lab work"]
    Local["Browser storage · theme, motion and syllabus notes"]
    UI <-->|"HTTP requests and JSON"| API
    API <-->|"Validate and select a query"| Rules
    API <-->|"Parameters and rows"| ODBC
    ODBC <-->|"T-SQL and results"| DB
    SSMS -.-> DB
    UI -.-> Local
```

[Architecture PNG](docs/diagrams/preview/architecture.png) · [Application block diagram](docs/diagrams/preview/block_flow.png) · [Technical requirements](docs/Planning-baseline.md#2-technical-requirements-document-trd)

### From requirements to the finished interface

The starting problem was a set of separate registers. A withdrawal written in a batch list also changes who should appear on a later attendance sheet and who should receive next month's invoice. A shared enrollment record gives those decisions a common source.

| Stage | Design decision | Deliverable |
|---|---|---|
| Requirements | Define one center, one operator and the academic workflows. | [Product requirements](docs/Planning-baseline.md#1-product-requirements-document-prd) |
| Data model | Establish keys, cardinalities and the meaning of an enrollment's final day. | [ERD and dictionary](#entity-relationship-diagram) |
| Database | Create tables in dependency order, add sample records and enforce cross-table rules. | [SQL Server scripts](#fresh-database) |
| Laboratory work | Exercise each DBMS concept against the same example records. | [Twelve reproducible exercises](#dbms-laboratory-guide) |
| Application | Expose validated operations through Flask and pyodbc. | [API contract](#flask-api) |
| Interface | Add searchable records, reports, responsive themes and optional Liquid Glass motion. | [Dashboard and controls](#using-the-dashboard) |
| Review | Compare the UI with SQL results and record the remaining limitations. | [Test evidence](docs/Verification.md) |

### How a register reaches the database

Consider a staff member marking attendance for Math A. The browser first asks for the roster eligible on that session date. When staff save a set of marks, the request succeeds or fails as a unit.

```mermaid
sequenceDiagram
    actor Staff
    participant UI as Browser
    participant API as Flask
    participant DB as SQL Server
    Staff->>UI: Open a session register
    UI->>API: GET /api/sessions/{id}/attendance
    API->>DB: Read eligible roster and marks
    DB-->>API: Include unmarked students
    API-->>UI: 200 with records
    Staff->>UI: Fill pending marks and save
    UI->>API: POST records
    API->>API: Validate fields and statuses
    API->>DB: Insert marks in one transaction
    alt All rows valid
        DB-->>API: Inserts accepted
        API->>DB: Commit
        API-->>UI: 201 with inserted count
        UI->>API: Refresh records and summaries
    else Duplicate or ineligible entry
        DB-->>API: Constraint or trigger error
        API->>DB: Roll back any open transaction
        API-->>UI: 409 duplicate or 422 ineligible
    end
```

The preview follows a separate path. It reads the bundled API responses directly in the browser and disables saves. SSMS is a database administration tool. A running Flask request never passes through SSMS.

## Entity relationship diagram

The central record is an **enrollment**. A student can attend multiple batches, and each batch can contain many students. Each enrollment identifies one student's agreement with one batch. Attendance, invoices and results use that enrollment ID so that the same student can have separate histories in different subjects.

```mermaid
erDiagram
    Guardians ||..o{ Students : has
    Students ||..o{ Enrollments : enrolls
    Teachers ||..o{ Batches : teaches
    Subjects ||..o{ Batches : "offered in"
    Batches ||..o{ Enrollments : contains
    Batches ||..o{ ClassSessions : holds
    ClassSessions ||--o{ Attendance : records
    Enrollments ||--o{ Attendance : receives
    Enrollments ||..o{ FeeInvoices : "billed for"
    FeeInvoices ||..o{ Payments : receives
    Batches ||..o{ Exams : conducts
    Enrollments ||--o{ Results : receives
    Exams ||--o{ Results : produces
```

Read each line from the double bar to the crow's foot. One parent can have **zero or many** child rows. Each child references **exactly one** parent on that line. A solid line means the parent key forms part of the child's primary key. A dashed line means the child has its own independent key.

**[Open the full ERD with all 66 attributes](docs/diagrams/preview/erd.png)** · [Editable Mermaid source](docs/diagrams/source/ERD.mmd) · [Data types, lengths and nullability](docs/Planning-baseline.md#28-data-dictionary) · [Relational schema](docs/Design-and-demo.md#relational-schema)

<details>
<summary><strong>Expand the physical ERD with primary, foreign and unique keys</strong></summary>

[![ClassLedger physical ER diagram with the 12 tables, their attributes and 13 foreign keys](docs/diagrams/preview/erd.png)](docs/diagrams/preview/erd.png)

The repeated labels A, B and C each mark a group of columns that must be unique together. For example, a student ID can appear many times in Enrollments, but the pair of student ID and batch ID can appear only once.

</details>

### The 12 tables in dependency order

| Table | Primary key | Foreign keys | What one row represents | Seed rows |
|---|---|---|---|---:|
| `Guardians` | `GuardianID` | — | One guardian and their contact details | 3 |
| `Students` | `StudentID` | `GuardianID` | One admission and student profile | 4 |
| `Teachers` | `TeacherID` | — | One teacher and employment status | 2 |
| `Subjects` | `SubjectID` | — | One subject with a unique name | 2 |
| `Batches` | `BatchID` | `SubjectID`, `TeacherID` | A teaching group, capacity and standard monthly fee | 3 |
| `Enrollments` | `EnrollmentID` | `StudentID`, `BatchID` | One student–batch agreement, dates, status and agreed fee | 6 |
| `ClassSessions` | `SessionID` | `BatchID` | A dated class with a time range and optional topic | 3 |
| `Attendance` | `SessionID` + `EnrollmentID` | Both primary key columns | One attendance mark for one eligible enrollment | 7 |
| `FeeInvoices` | `InvoiceID` | `EnrollmentID` | One charge for a billing month | 11 |
| `Payments` | `PaymentID` | `InvoiceID` | One installment against an invoice | 5 |
| `Exams` | `ExamID` | `BatchID` | One assessment with a date and maximum score | 2 |
| `Results` | `ExamID` + `EnrollmentID` | Both primary key columns | One recorded score for one eligible enrollment | 4 |

The schema has **12 primary keys, 13 foreign keys, 4 unique constraints, 4 defaults and 16 check constraints**. The four unique constraints protect `SubjectName`, the student–batch pair, the batch–date–start-time triple and the enrollment–billing-month pair.

### Why the design targets Third Normal Form

| Normal form | Design decision | Practical effect |
|---|---|---|
| **1NF** | Every class meeting and installment has its own row. | A second payment adds a row without changing the first payment or adding another column. |
| **2NF** | A mark depends on both parts of its composite key. | `ExamID` identifies the exam and `EnrollmentID` identifies the learner's agreement. A score requires both. |
| **3NF** | Guardian contact details, teacher details and subject names live with their respective entities. | Updating a guardian's phone once covers both siblings. A batch references its teacher without copying that teacher's contact details. |

Three columns deliberately represent different fee facts. `Batches.MonthlyFee` is the standard price, `Enrollments.AgreedMonthlyFee` is the student's agreement, and `FeeInvoices.AmountDue` is the amount issued for a particular month. Changing a standard fee should preserve earlier agreements and charges. SQL views calculate balances and percentages when queried.

## Database logic

### Eligibility and historical records

An active enrollment has a `NULL` end date. A completed or withdrawn enrollment requires an `EnrollmentEndDate` on or after its start date. **The final day counts.** An event is eligible when its batch matches and its date falls inside that interval.

Chen Wei's Math A enrollment runs from 5 to 20 September 2026. His Algebra result on the 20th is valid. He leaves the Math A roster on the 21st and remains eligible for Physics A through a separate enrollment. A check of his current student status alone would miss that distinction.

### Fees and installments

- A single day of enrollment in a month qualifies for the full agreed monthly charge. There is no daily proration. The billing month is stored as its first day.
- One invoice may receive multiple payments through **Cash**, **Bank Transfer** or **Mobile Banking**. The invoice fixes the enrollment, billing month and issued amount.
- A zero balance is **Settled**, including an invoice with a zero charge. Positive balances are **Unpaid** or **Partially paid**. Overdue status starts after the due date according to the SQL Server date.
- All money is in Bangladeshi taka (BDT, ৳). SQL Server stores amounts as `DECIMAL(10,2)`. The API serializes money with two decimal places.

**Worked example.** Math A costs ৳1,000.00 per month. Bilal agreed to ৳800.00 and paid ৳300.00 in September, leaving ৳500.00. Asha paid ৳600.00 and ৳400.00 against a single ৳1,000.00 invoice. The invoice view groups installments by invoice before joining charges, so Asha's invoice contributes exactly ৳1,000.00 to total billing.

[![September invoice list with settled, partially paid, unpaid and zero-fee examples](docs/ui/september-invoices.png)](docs/ui/september-invoices.png)

### Four views

| SQL view | Unit of a result row | How the application uses it |
|---|---|---|
| `vw_StudentEnrollmentDetails` | One enrollment | Student, batch, subject, teacher, agreed fee and enrollment dates |
| `vw_AttendanceSummary` | One enrollment | Eligible sessions, status counts, missing marks, incomplete registers and attendance percentage |
| `vw_InvoiceBalances` | One invoice | Charge, payment count, paid total, balance, payment status and overdue flag |
| `vw_ExamResultDetails` | One eligible enrollment per exam | Recorded score and percentage or a pending result |

[View definitions](database/03_views.sql)

### Three transactional procedures

| Procedure | What happens inside the transaction |
|---|---|
| `usp_CreateEnrollment` | Locks the batch, verifies the student exists, checks duplicate membership, batch status and available capacity, then uses the agreed fee or the standard fee. |
| `usp_IssueInvoice` | Locks the enrollment, checks overlap with the requested billing month and copies the agreed charge onto the invoice. |
| `usp_RecordPayment` | Locks the invoice, checks the proposed installment against existing payments and inserts it if allowed. |

The procedures use `UPDLOCK` and `HOLDLOCK` on the relevant parent record to coordinate competing writes. They run with `XACT_ABORT ON` and use `TRY/CATCH` to roll back failures. The Flask connection also has autocommit disabled, so the request controls the final transaction outcome.

[Procedure definitions](database/05_workflows.sql)

<details>
<summary><strong>Eight triggers and the integrity rule each protects</strong></summary>

All eight are SQL Server `AFTER` triggers. They inspect sets of changed rows through `inserted` and, when comparing old values, `deleted`. A failing rule raises an error for the statement.

| Trigger | Event | Rule |
|---|---|---|
| `trg_Attendance_ValidateBatch` | Insert, update | Session and enrollment must share a batch and eligible date. |
| `trg_Results_ValidateBatchAndMarks` | Insert, update | Match the exam batch and date. Reject scores above the exam total. |
| `trg_Payments_PreventOverpayment` | Insert, update | Compare summed payments for each affected invoice with its issued charge. |
| `trg_Batches_CheckCapacity` | Update | Reject capacity below the occupied seat count. |
| `trg_Enrollments_CheckHistory` | Insert, update | Check active capacity and protect linked attendance, invoices and results against incompatible enrollment changes. |
| `trg_ClassSessions_CheckHistory` | Update | Preserve the eligibility of recorded attendance when a session changes. |
| `trg_Exams_CheckHistory` | Update | Preserve eligibility and score limits for existing results. |
| `trg_FeeInvoices_CheckHistory` | Update | Keep the issued amount, enrollment and billing month fixed. |

A procedure coordinates the steps of a supported operation. A trigger can also protect the affected table when someone writes directly in SSMS. For example, the payment procedure checks the amount before insertion and the payment trigger checks the resulting total. A foreign key alone cannot enforce that aggregate rule.

[Trigger definitions](database/04_integrity.sql)

</details>

## Flask API

[backend/app.py](backend/app.py) serves the web client and implements routes, connection handling and error responses. [backend/model.py](backend/model.py) defines accepted fields, data types, read queries and sort orders. Table and column names come from the application. User values are bound as SQL parameters.

Paths below are relative to `http://127.0.0.1:5000`. Replace `{id}` with an ID returned by the corresponding collection. Requests containing a body use `Content-Type: application/json` and `snake_case` fields.

| Method | Path | Purpose |
|---|---|---|
| GET | `/api/health` | Check connectivity and selected database |
| GET, POST | `/api/guardians`, `/api/students`, `/api/teachers`, `/api/subjects`, `/api/batches` | List or create master records. Add `?q=Shah` to search a collection by name. |
| PATCH | `/api/{resource}/{id}` | Edit selected fields of one of the five master resources above |
| GET, POST | `/api/enrollments` | List enrollment details or enroll a student in a batch |
| GET, POST | `/api/sessions` | List or schedule class sessions |
| GET, POST | `/api/sessions/{id}/attendance` | Read the eligible roster or insert pending attendance marks |
| GET, POST | `/api/invoices` | List invoice balances or issue a monthly invoice |
| GET | `/api/payments` | List payment history |
| POST | `/api/invoices/{id}/payments` | Record an installment against the specified invoice |
| GET, POST | `/api/exams` | List or create assessments |
| GET, POST | `/api/exams/{id}/results` | Read an exam roster or insert pending scores |
| GET | `/api/reports/attendance`, `/api/reports/outstanding-fees` | Attendance summaries and invoices with positive balances |
| GET | `/api/reports/payments`, `/api/reports/results` | Payment history and eligible exam results |

### Read a student record

Keep Flask running and open a second PowerShell window.

```powershell
$base = 'http://127.0.0.1:5000/api'
(Invoke-RestMethod "$base/students?q=Shah").students |
    Select-Object student_id, student_name, guardian_name
```

On the untouched seed, Asha Shah and Diya Shah both reference Meera Shah. This query reads the local database. The global search in the browser filters records that the application has already loaded.

### Submit an attendance mark

Use a disposable database for writes. First call `GET /api/sessions` to identify the session. Then call `GET /api/sessions/{id}/attendance`. Choose a row whose `attendance_status` is `null`. Use its **enrollment ID**, which can differ from the student ID.

For example, if the unmarked row has `enrollment_id` 4, the following is a request body for `POST /api/sessions/{id}/attendance`.

```json
{
  "records": [
    { "enrollment_id": 4, "attendance_status": "Present" }
  ]
}
```

A successful one-row submission returns HTTP 201 with `inserted_count` equal to 1. Repeating that submission returns 409. A record belonging to another batch fails with 422 and the request rolls back. The register accepts pending marks only.

Use ISO dates such as `2026-09-21` and times such as `09:00` or `09:00:00`. Amounts and marks accept at most two fractional digits. Invalid input can return 400, absent resources 404, and a non-JSON write 415. A database connection or configuration failure returns 503. Error responses include `status`, `code` and `message`.

## Using the dashboard

The current interface has seven workspaces. The sidebar collapses on desktop and opens as a drawer on small screens. On phones, active batches become stacked cards. Wide report tables scroll within their own panels.

| Workspace | Typical task |
|---|---|
| **Dashboard** | Review the schedule, student count, active batches, attendance, payments and fee overview. Open **Add Student** or **Mark Attendance**. |
| **Batches & Schedules** | Create subjects, assign teachers to batches, enroll students, check capacity and schedule sessions. |
| **Students** | Register a guardian, link a new student to that guardian, and maintain student and teacher details. |
| **Attendance** | Open a session, record pending marks and inspect attendance summaries. |
| **Fee Management** | Issue monthly invoices, record installments and review outstanding balances. |
| **Exams & Results** | Create an exam, open **Scores** and review each eligible student's result. |
| **Reports** | Inspect attendance, outstanding fees, payment history and exam performance. |

### Reading the four dashboard figures

The preview uses **Monday, 21 September 2026** as its class date. Financial totals cover the full seeded month, including later payments. Flask uses the current day in **Asia/Dhaka** for the dashboard. Refresh the page after midnight or after changes made outside the app.

| Card | Preview | Calculation |
|---|---:|---|
| Total Students | 4 | Count all student profiles. Asha counts once even though she attends two batches. |
| Active Batches | 3 | Count batches with active status. Two of them have a session on the demo day. |
| Today's Attendance | 75% | Three attended marks out of four counted marks. One additional mark is missing. |
| Monthly Fee Collection | ৳2,500.00 | Sum the five payments dated in September, regardless of invoice month. |

**Attendance** = 100 × (Present + Late) ÷ (Present + Late + Absent). Excused and unmarked entries are excluded. An empty denominator displays a dash. The daily metric counts attendance opportunities across sessions, so one student attending two classes contributes twice.

**Batch fee status** uses invoices for the displayed billing month. **Pending** means an issued invoice has a positive balance. **Paid** means every issued balance is zero. **No invoice** means there are no invoices for the batch that month. A paid badge alone cannot establish that every eligible enrollment has been billed.

### Liquid Glass and accessibility

The latest interface keeps neutral surfaces around dense tables and uses teal-to-blue gradients for the welcome banner, primary actions and active navigation. Status labels accompany colors so a user can read the meaning directly.

- **Light and dark modes.** The first visit follows the device preference. Use the sun or moon in the header to switch. The browser remembers the preference when storage is available.
- **Glass motion.** A translucent drop follows the pointer, stretches with movement and fades at rest. A reflective outline moves between controls. Buttons respond with a short ripple. The effect leaves the native cursor and click targets intact.
- **Motion controls.** Use **Admin → Glass motion** to opt out. Pointer effects are disabled for touch-only devices, reduced motion and forced colors. The switch is hidden in those cases.
- **Keyboard and alerts.** Press **Ctrl+K** or **⌘K** for global search. Use **Escape** to dismiss an open menu or dialog. The bell links to unmarked attendance, open invoice balances and pending exam scores.
- **Syllabus progress.** The demo uses labeled examples. In Flask, choose **Set progress** and enter a whole percentage from 0 to 100. The note belongs to this browser, site address and batch ID. It is never saved in SQL Server. Clearing local storage removes it. Clear old notes if you switch databases at the same address.

[![Dark-mode ClassLedger dashboard showing the Liquid Glass highlight on the attendance card](docs/ui/dashboard-dark.png)](docs/ui/dashboard-dark.png)

<details>
<summary><strong>More screenshots · Attendance, exam results and mobile layout</strong></summary>

**Attendance register** — Two recorded values remain visible while Diya's entry is still open.

[![Math A register for 21 September showing an unmarked student](docs/ui/math-register.png)](docs/ui/math-register.png)

**Exam results** — A missing result and a recorded zero produce different statuses.

[![Exam results showing a pending score and a recorded zero](docs/ui/exam-results.png)](docs/ui/exam-results.png)

**Mobile dashboard**

<img src="docs/ui/mobile.png" width="360" alt="Mobile dashboard with compact navigation and stacked batch details">

</details>

### How the interface is built

[web/index.html](web/index.html) defines the page shell, navigation, dialog and dashboard template. [web/app.js](web/app.js) handles requests, forms, registers and tables. [web/dashboard.js](web/dashboard.js) calculates dashboard summaries, searches loaded records and manages theme preferences. [web/style.css](web/style.css) defines the color tokens and responsive layouts.

[web/glass.js](web/glass.js) uses pointer events and `requestAnimationFrame` to animate one reusable overlay. Its smoothing accounts for elapsed time, and the animation loop stops when the pointer settles. [web/glass.css](web/glass.css) defines the reflections, frosted surfaces and opaque fallbacks. The overlay ignores pointer events and is hidden from assistive technology.

The application bundles its illustration, fonts and icons locally. The asset licenses are included for [DM Sans](web/assets/dm-sans-license.txt), [Noto Sans Bengali](web/assets/bengali-license.txt) and [Lucide](web/assets/lucide-license.txt).

## DBMS laboratory guide

Open [database/06_labs.sql](database/06_labs.sql) in SSMS **after** installing the database. Use a disposable, freshly seeded copy. Select `ClassLedgerDB` and run one complete numbered section at a time. Capture the SQL, selected database and result grid or Messages pane. Lab 5 needs rights to create a temporary demonstration user and grant permissions.

| Lab | Topic | Evidence to capture on the original seed |
|---:|---|---|
| 1 | SQL Server and SSMS | Engine version, edition, `DB_NAME()` and the SSMS **Help → About** window |
| 2 | DDL | Create, alter and drop `#Lab2`. Inspect its two columns before dropping it. |
| 3 | DML | Use `OUTPUT` to show an insert, an update from 300 to 350 and a delete. The remaining amount is 200. |
| 4 | DQL | Filter September invoices with `WHERE`, `GROUP BY`, `HAVING` and `ORDER BY`. Math A totals ৳2,800.00 and Physics A totals ৳1,200.00. |
| 5 | DCL and TCL | Observe `GRANT`, `DENY` and `REVOKE` with a disposable user. In the transaction example, 550 before rollback becomes 300 after rollback. |
| 6 | Built-in functions | Five installments total ৳2,500.00 and average ৳500.00. The inclusive date calculation gives Chen 16 days in Math A. |
| 7 | Set operators | Active Math A and Physics A yield 4 IDs with `UNION`, 1 with `INTERSECT` and 2 with Math A `EXCEPT` Physics A. |
| 8 | Joins | `INNER JOIN` returns three teacher assignments. `LEFT JOIN` retains invoices that have no matching payment. |
| 9 | Nested queries | A correlated subquery compares each score with its own exam average. Asha and Chen exceed the Algebra average. |
| 10 | Views | Inspect six enrollment details, six attendance summaries, five eligible exam rows and totals for 11 invoices. |
| 11 | Triggers | A multi-row update attempts 51 out of 50. The test catches SQL error 51103 and rolls back. |
| 12 | Control structures | `IF` detects unpaid balances, `CASE` labels invoice status and `WHILE` returns outstanding balances of ৳1,500.00 for September and ৳3,000.00 for October. |

## Verification and troubleshooting

### Reconcile the seed in SSMS

The following read-only query groups invoices by their billing month. The **Paid** column shows amounts applied to those invoices, even if an installment arrived in a different month. The dashboard collection card groups by payment date.

```sql
USE ClassLedgerDB;
GO

SELECT BillingMonth,
       COUNT(*)       AS InvoiceCount,
       SUM(AmountDue) AS Billed,
       SUM(TotalPaid) AS Paid,
       SUM(Balance)   AS Outstanding
FROM dbo.vw_InvoiceBalances
GROUP BY BillingMonth
ORDER BY BillingMonth;
```

| Billing month | Invoices | Billed (BDT) | Paid (BDT) | Outstanding (BDT) |
|---|---:|---:|---:|---:|
| 2026-09-01 | 6 | 4,000.00 | 2,500.00 | 1,500.00 |
| 2026-10-01 | 5 | 3,000.00 | 0.00 | 3,000.00 |
| **All months** | **11** | **7,000.00** | **2,500.00** | **4,500.00** |

The final row is the sum of the two result rows. The counts and amounts above are a reference for a fresh seed. Preserve your own baseline when upgrading.

### Practical checks

Use an isolated installation for any write test. Start each independent case from a known baseline.

| Try this | Expected behavior |
|---|---|
| Submit a student linked to an existing guardian, then submit a blank name. | The first request returns 201. The blank name returns 400. |
| Enroll Asha in Math A again. Try enrolling another eligible student in a full batch. | Each request returns 409. No extra seat is taken. |
| Create a session with the end time before the start time. Repeat an existing start in the same batch on the same date. | Invalid times return 400. Duplicate starts return 409. |
| Send a register containing one valid pending mark and an enrollment from another batch. | The request returns 422. Reopen the register and verify the valid mark was rolled back too. |
| Score an eligible pending exam above its maximum. | The request returns 422. The result stays pending. |
| Pay ৳200.00 against Bilal's ৳500.00 balance, then attempt another ৳301.00. | The first payment reduces the balance to ৳300.00. The second should return 409 and leave the balance unchanged. |

See the [verification record](docs/Verification.md) for checks already performed and their environments. The [test guide](tests/README.md) explains how to reproduce the read-only schema checks and the isolated migration scenarios. The migration test runner creates databases and requires empty, disposable SQL Server instances.

### Common setup problems

| Symptom | What to check |
|---|---|
| The Save button is disabled. | `Preview.html` is the read-only edition. Start Flask and open the local URL. |
| The browser cannot connect to port 5000. | Keep the Flask terminal open, check its startup messages and use the address it prints. |
| ODBC reports a missing driver. | Run `.\.venv\Scripts\python.exe -c "import pyodbc; print(pyodbc.drivers())"` and confirm the driver name matches the connection string. |
| `/api/health` returns 503. | Check the environment variable in the terminal that launched Flask, SQL Server service, instance, database name, access rights and certificate settings. |
| Health succeeds but a page fails to load. | Run the schema checks. Verify the end-date column and scripts 03–05 on the same instance. |
| No classes appear today or the monthly total is zero. | The live dashboard follows the Dhaka calendar. The sample sessions are in September 2026. Search Sessions or use the offline preview. |
| Motion is unavailable. | Check the pointer device, operating-system accessibility preferences and **Admin → Glass motion**. |

## Current limits

- **Scope.** One trusted operator runs the app locally. The Admin pill identifies the workspace. There is no account system, multi-branch support or online payment gateway.
- **Enrollment.** The current procedure checks student existence, batch status and capacity. It still permits an inactive or graduated student and an enrollment before admission. The unique student–batch pair also prevents a second enrollment in the same batch after withdrawal.
- **Attendance reporting.** `MissingMarks` belongs to the individual enrollment. `IncompleteRegisters` counts eligible sessions where someone is missing a mark. The API currently derives `is_provisional` from the session-level value, so a fully marked student can still appear provisional.
- **Corrections.** The register API inserts pending attendance and exam records. Existing marks are read-only in the interface. The five master resources support edits. There is no hard-delete workflow.
- **Scheduling.** The database rejects an identical batch, date and start time. It does not detect every possible overlap between two different time ranges.
- **Financial use.** This is a classroom ledger. Additional precision and payment-integrity checks remain in the [correction plan](PROJECT_INSTRUCTIONS.md#approved-correction-sequence).

## Repository guide

```text
ClassLedger/
├── README.md
├── Preview.html                    Offline demonstration
├── requirements.txt                Python dependencies
├── PROJECT_INSTRUCTIONS.md         Scope and review workflow
├── database/
│   ├── 00_database.sql … 05_workflows.sql
│   ├── 06_labs.sql                 Twelve laboratory exercises
│   └── migrations/                 Upgrade scripts for existing databases
├── backend/
│   ├── app.py                      HTTP routes and database transactions
│   └── model.py                    Validation and read queries
├── web/
│   ├── index.html                  Page shell and dashboard template
│   ├── app.js, dashboard.js        Forms, records and dashboard behavior
│   ├── style.css                   Themes and responsive layout
│   ├── glass.css, glass.js         Optional pointer effects
│   └── assets/                     Local fonts, icons and illustration
├── tests/                          SSMS checks and migration tests
└── docs/
    ├── Planning-baseline.md        PRD, TRD and data dictionary
    ├── Design-and-demo.md          Relational design and presentation guide
    ├── Verification.md             Recorded test results and limitations
    ├── diagrams/                   Mermaid sources and rendered PNGs
    ├── Overview.png                Dashboard preview
    └── ui/                         Screenshots and motion walkthrough
```

For a project defense, start with the [requirements](docs/Planning-baseline.md), follow one enrollment through the [relational model](docs/Design-and-demo.md), and reconcile the invoice totals in SSMS before showing the browser. The [presentation sequence](docs/Design-and-demo.md#presentation-sequence-about-six-minutes) provides a six-minute demonstration plan.
nd a modern, responsive interface.
