# Design, verification and presentation

## Relational schema

The [data dictionary](Planning-baseline.md#28-data-dictionary), [Mermaid ERD](diagrams/source/ERD.mmd), [rendered diagram](diagrams/preview/erd.png) and [table definitions](../database/01_tables.sql) describe the same 12 relations. Read each row as a primary key followed by its remaining attributes. Each component of the composite keys in Attendance and Results references its own parent.

| Relation | Primary key | Remaining attributes |
|---|---|---|
| Guardians | GuardianID | GuardianName, Phone, Email, Address |
| Students | StudentID | GuardianID, StudentName, DateOfBirth, Phone, AdmissionDate, StudentStatus |
| Teachers | TeacherID | TeacherName, Phone, Email, JoiningDate, TeacherStatus |
| Subjects | SubjectID | SubjectName, Description |
| Batches | BatchID | SubjectID, TeacherID, BatchName, AcademicLevel, MonthlyFee, Capacity, BatchStatus |
| Enrollments | EnrollmentID | StudentID, BatchID, EnrollmentDate, AgreedMonthlyFee, EnrollmentStatus, EnrollmentEndDate |
| ClassSessions | SessionID | BatchID, SessionDate, StartTime, EndTime, Topic |
| Attendance | SessionID, EnrollmentID | AttendanceStatus, Remarks |
| FeeInvoices | InvoiceID | EnrollmentID, BillingMonth, AmountDue, DueDate |
| Payments | PaymentID | InvoiceID, AmountPaid, PaymentDate, PaymentMethod, TransactionReference |
| Exams | ExamID | BatchID, ExamName, ExamDate, TotalMarks |
| Results | ExamID, EnrollmentID | MarksObtained, Remarks |

`EnrollmentEndDate` describes the last eligible day of a specific enrollment. It depends on that enrollment, just like its start date. A student's two enrollments may end on different days. The status alone cannot identify the end date. Active requires NULL. Completed and Withdrawn require a verified date on or after `EnrollmentDate`. The two dates can be equal.

For example, Chen Wei's Math A enrollment includes 20 September 2026 and ends that day. Chen remains eligible for that day's Algebra quiz, has no Math A attendance obligation on 21 September and has a Math A invoice for September alone. The separate Physics A enrollment stays open.

Guardians → Students; Teachers and Subjects → Batches; Students and Batches → Enrollments; Batches → ClassSessions and Exams; ClassSessions and Enrollments → Attendance; Enrollments → FeeInvoices → Payments; Exams and Enrollments → Results. Each referenced parent can have zero or more children. Each FK is required.

Subjects has unique SubjectName. Enrollments has unique (StudentID, BatchID), FeeInvoices unique (EnrollmentID, BillingMonth), and ClassSessions unique (BatchID, SessionDate, StartTime). Attendance and Results use paired primary keys. Other tables use identity primary keys. For exact types, nullability, defaults and constraints, use 01_tables.sql.

Each installment or meeting is a separate row (1NF). A score depends on both the exam and enrollment (2NF). Keeping guardian contact data on its guardian, and teacher details on its teacher, avoids transitive dependencies (3NF). A batch price, enrollment agreement and issued invoice amount represent separate facts. Balances and attendance percentages are calculated.

## Billing, eligibility and concurrency

An enrollment active for any day of a billing month incurs its full agreed fee, including a zero fee. The stored month is day one. The operator chooses a due date on or after that day. Zero-balance invoices are settled. A positive balance is overdue on the day after its due date. Monthly invoice and payment procedures lock the enrollment or invoice first. Enrollment creation locks its batch before counting seats. Unique constraints remain active for concurrent requests. The triggers validate attendance, results and payments and guard incompatible parent edits. Use the procedures to create enrollments, invoices and payments.

Attendance uses the event date to determine eligibility. Present and Late count as attended, Absent counts in the denominator, Excused is excluded, and missing marks make the register provisional. An empty denominator is NULL. The current API also labels a student provisional when a classmate has a missing mark. Group 4 will separate the two indicators. Missing exam scores remain pending. A recorded zero is a valid score.

## Presentation sequence (about six minutes)

1. Introduce the one-center problem. Trace one student from guardian to enrollment in the ERD.
2. Open Dashboard → Fee Overview. Reconcile all-time billed, received and outstanding amounts with vw_InvoiceBalances in SSMS. The monthly KPI uses the payment date.
3. Show the Shah siblings in Students and the empty seeded Math B batch in Batches & Schedules.
4. Open the September 21 Math A register. Show the unmarked student and the provisional attendance report.
5. Inspect Asha’s installments and Chen’s unpaid invoice. Show an invoice with zero agreed fee as settled.
6. Open the Algebra and Mechanics score sheets to compare a recorded zero and a pending mark. Demonstrate a rejected duplicate enrollment or overpayment on a disposable copy. Finish with the matching section of 06_labs.sql.

## Acceptance checks

Use an isolated practice database for write tests. Start with a valid guardian, student and active batch, enroll, create a session on or after enrollment, save attendance, issue an invoice, record two payments, create an exam and save a score. Verify each result through the corresponding table or view in SSMS.

- Duplicate enrollment or session returns 409. Full batch returns 409. Invalid session times return 400.
- A mixed attendance submission containing an ineligible enrollment returns 422; all inserted marks roll back.
- Duplicate monthly invoice returns 409. A month outside the enrollment period returns 422.
- Installments equal to the open balance succeed. Overpayments return 409, including two concurrent requests competing for one balance.
- Wrong-batch scores or marks above TotalMarks return 422. Duplicate result returns 409. Zero is accepted.
- Guardian, student, teacher, subject and batch edits support PATCH. The current form sends all displayed fields. Referenced parents have no hard-delete action.
- Fresh seed: 6 enrollment summaries, 6 attendance summaries, 11 invoice balances and 5 eligible exam-result rows. Changes made through the application change these counts.

## API

JSON collection reads and POST creation: /api/guardians, /api/students, /api/teachers, /api/subjects, /api/batches, /api/enrollments, /api/sessions, /api/invoices and /api/exams. The five master collections support PATCH /api/{collection}/{id}. Master list search uses `?q=`. The enrollment view returns `enrollment_date` and `enrollment_end_date`. The latter is null for active enrollment.

GET /api/sessions/{id}/attendance and /api/exams/{id}/results return eligible rosters. POST to the same URL with a records array (enrollment_id plus attendance_status or marks_obtained, optional remarks). POST /api/invoices/{id}/payments takes amount_paid, payment_date, payment_method and optional transaction_reference. GET /api/payments returns payment history. GET /api/reports/attendance, /outstanding-fees, /payments and /results under /api/reports expose the four reports. Fields, types, constraints and defaults are listed in backend/model.py. Use ISO dates, whole-second times and decimal amounts with at most two fraction digits.
