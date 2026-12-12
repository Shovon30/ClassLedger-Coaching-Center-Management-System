# Verification record

## Glass motion · 12 December 2026

Chromium checks on the standalone ClassLedger preview covered all seven main pages in both themes. Use the following steps with a mouse or trackpad to repeat them.

1. Move over adjacent sidebar entries, tabs, cards and table rows. The outline tracks the target and the drop stretches with movement. Leave the mouse still for a second. The moving drop fades and the hovered edge stays lit. The test found no ongoing animation after settling.
2. Click **Add Student** and move into an input. A click wave appeared and the highlight followed the input inside the dialog. Typing cleared it. Escape dismissed the form. Navigation, search, notifications and the read-only restrictions remained functional.
3. In **Admin**, turn off **Glass motion**. Reload and move over a card. No cursor layer appeared. Re-enabling restored it. Persistence was checked with browser storage enabled.
4. Enable reduced motion or forced colors. The cursor layer disappeared. In a simulated 390-pixel touch-only browser, the sidebar and Fee Management opened by touch with no cursor layer.

The updated resting dashboard passed the sampled contrast check at the eight widths listed below, with a minimum of 4.71:1. This check excludes transient animation frames. No SQL, API or transaction logic changed. This run covered the browser interface only.

## Dashboard and theme update · 12 December 2026

This UI check used Chromium, the standalone HTML and Flask against a disposable SQL Server 2022 database. All write tests used fictional data. The owner's database was untouched.

| Reproduction | Observed result |
|---|---|
| Open Preview.html and inspect the four cards. Compare with Flask using a browser clock fixed at 21 September 2026 in Dhaka. | Both showed 4 students, 3 active batches, 75% attendance (3 of 4 counted marks, 1 unmarked) and ৳2,500.00 from five September payments. Math A was Pending, Physics A Paid and Math B had no invoice. |
| Use the normal December date with the original seed in Flask. | The dashboard showed no classes, no attendance rate and ৳0.00 for that month. |
| Toggle the theme, collapse the sidebar, use Ctrl+K to search for Shah, open notifications, attendance and exam dialogs. Navigate through every main page and tab at 1440 and 390 pixels. | The hero kept its dimensions after switching. Search found the two students and guardian. Navigation, filters, dialogs and read-only restrictions worked. No uncaught browser errors or HTTP failures in the final interaction run. |
| In Flask try syllabus progress 101, then 65. Switch themes and reload. | 101 was rejected. The selected theme and 65% were retained locally. |
| On a disposable fresh seed only, open Add Student in dark mode at 390 pixels, choose guardian 1, enter a name and 1 September 2026, and save. | POST returned HTTP 201. The count increased from 4 to 5 and the name appeared under Students. No changes were made to the distributed snapshot. |
| Enable reduced motion and change the active page. Inspect wide tables at phone width. | No active motion during the reduced-motion check. Wide reports are keyboard-focusable and scroll within the table panel. |

After the fixes, axe-core reported no violations under the WCAG 2.0 and 2.1 A/AA tags on the tested dashboards, Add Student form, and selected batch, fee and report screens at desktop or mobile widths. A separate contrast check sampled backgrounds behind visible dashboard text with glyphs hidden in both themes at 320, 390, 501, 713, 961, 1080, 1280 and 1440 pixels. The lowest measured ratio was 4.75:1 or better. The test includes the gradient overlays. These targeted checks cover a subset of WCAG. Other browsers, assistive technologies and the owner's installation still need independent review.

For a manual repeat, open the preview and try each row above. Use a disposable database for the write check. Tab to the report table and use arrow keys to reveal its last column. Verify the phone navigation closes on Escape. For contrast testing, use the final rendered text background including overlays. The raw gradient endpoints alone are insufficient.

## Group 1 · 12 December 2026

Runtime tests used isolated SQL Server 2022 Developer instances, build 16.0.4335.5, and pyodbc 5.2.0 on Linux. The tests used fictional records. The project owner's Windows database was outside this run. SSMS steps are provided for reproduction. See [test instructions](../tests/README.md).

| Test | Observed result |
|---|---|
| Fresh installation, scripts 00–05 | Passed. 52 rows across 12 tables, BDT 7,000.00 billed and BDT 2,500.00 received. Two repeat runs added zero columns and filled zero dates. |
| Legacy active enrollment | Passed. Added one nullable DATE column and left the enrollment open. |
| Legacy withdrawn and completed enrollments | Passed. Missing dates stopped the upgrade. Two verified dates were accepted. Historical attendance, exam, invoice and payment records matched their input values. |
| Input and history errors | Passed. 51303 rejected mismatched identity or an attempt to change a verified date. 51304 rejected missing or reversed dates and conflicts with attendance, examination or invoice history. |
| Forced failure before commit | Passed on both legacy fixtures. The column addition and check replacement rolled back. The original rows and status check survived. |
| Inventory on all three scenarios | Passed. 12 tables, 66 columns, 12 primary keys, 13 foreign keys, four unique constraints, four defaults, 16 checks, four views, eight enabled triggers and three procedures. |
| Additional recovery rehearsal | Passed. Created a copy-only full backup with checksum, ran RESTORE VERIFYONLY and restored under a separate database name. All 52 records matched across the 12 tables. |
| Additional protection checks | Passed. Preserved an open caller transaction, detected and revalidated a disabled check and preserved a differently defined custom status constraint. |

The documentation check compared SQL Server catalog data with the dictionary, relational schema and Mermaid source. All 66 names, SQL types and nullability rules matched the dictionary. All 13 relationship endpoints matched the diagram. The regenerated PNG was visually inspected for end-date visibility, joint uniqueness labels and readable relationships.

The additional recovery and protection checks were performed separately on the disposable installation. For a manual check, follow the backup procedure in the [installation guide](../README.md). On a disposable copy only, disable the combined status/date check in SSMS, run the schema checker and expect 51402. Run migration 001 and confirm the check is enabled and trusted again.

This group covers schema consistency and upgrade behavior. Billing precision, enrollment validation, individual attendance status, corrections and the application UI have separate acceptance tests scheduled in the [correction plan](../PROJECT_INSTRUCTIONS.md#approved-correction-sequence).

## Earlier application verification

The following checks ran on an isolated SQL Server 2022 Developer instance using the packaged Flask/pyodbc application. They did not access the project owner's Windows database.

- Built ClassLedgerDB with scripts 00–05, seeded the original four students, and exported the read-only preview from the real API responses before adding test records.
- Ran every section of 06_labs.sql in order and consumed the SQL Server results.
- Created a guardian, student, teacher, subject and batch through Flask. Changed a student phone and rejected a blank name.
- Created an enrollment and class session. Duplicate and full-batch enrollment were rejected. Duplicate session and invalid end time were rejected.
- Submitted a mixed valid/cross-batch attendance request and verified rollback. Recorded one valid mark, rejected its duplicate and verified the 100 percent attendance report.
- Issued an invoice, rejected a duplicate and an ineligible month, recorded an installment and rejected an overpayment. Two concurrent requests attempted the same remaining balance. One committed, one was rejected, and the invoice's final balance was zero.
- Created an exam, rejected a score above its maximum and a cross-batch score, recorded zero and rejected its duplicate. The results report showed the recorded zero.
- Chromium opened the dashboard, searched for the Shah students, created and edited a guardian, visited the teaching, attendance, fees, exams and report tabs, and opened session and exam registers.
- The self-contained snapshot rendered and remained navigable with networking disabled after initial load. The mobile dashboard fit a 390-pixel viewport. The managed test browser restricts direct file URLs; the test loaded the exact self-contained HTML over loopback.
