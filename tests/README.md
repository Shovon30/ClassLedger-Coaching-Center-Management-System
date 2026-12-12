# Group 1 verification

## SSMS checks for an installed database

Use the installation path in the [README](../README.md). Select ClassLedgerDB before running either script. Both scripts only read application data and metadata.

1. Run [00_record_counts.sql](sql/00_record_counts.sql) before and after migration. Compare the 12 counts, original enrollment fields and financial totals with your own baseline.
2. After scripts 03–05, run [01_schema_checks.sql](sql/01_schema_checks.sql). Check the inventory and the enabled, trusted status/date rule. Additional custom checks appear as **Review**.
3. Run the original migration again with empty verified input. Expect **Migration 001 complete**, **ColumnAdded = 0**, **VerifiedDatesApplied = 0**.
4. Save the SSMS Messages pane, inventory and redacted before/after results with the server version. A migration refusal requires review of the preceding result grid.

## Reproduce the upgrade tests

[Group 1 tests](group1_migration.py) use Python 3.12 and the project's existing pyodbc dependency. They create ClassLedgerDB and write fictional test data. Use an **empty, disposable SQL Server instance for each scenario**. The test account needs database creation rights and visibility of the instance databases. The runner rejects a connection outside master or an instance already containing a user database. It leaves the database available for inspection. Dispose of that test instance after review.

Install requirements as in the README. In PowerShell, choose the first empty test instance and run the following from the project root. Use the server names of your own test instances. Keep credentials private.

~~~powershell
$env:CLASSLEDGER_TEST_CONNECTION_STRING = 'DRIVER={ODBC Driver 18 for SQL Server};SERVER=TEST_FRESH;DATABASE=master;Trusted_Connection=yes;Encrypt=yes;TrustServerCertificate=no;'
.\.venv\Scripts\python.exe tests\group1_migration.py fresh

$env:CLASSLEDGER_TEST_CONNECTION_STRING = 'DRIVER={ODBC Driver 18 for SQL Server};SERVER=TEST_ACTIVE;DATABASE=master;Trusted_Connection=yes;Encrypt=yes;TrustServerCertificate=no;'
.\.venv\Scripts\python.exe tests\group1_migration.py active

$env:CLASSLEDGER_TEST_CONNECTION_STRING = 'DRIVER={ODBC Driver 18 for SQL Server};SERVER=TEST_CLOSED;DATABASE=master;Trusted_Connection=yes;Encrypt=yes;TrustServerCertificate=no;'
.\.venv\Scripts\python.exe tests\group1_migration.py closed
~~~

| Scenario | What the test constructs | Required outcome |
|---|---|---|
| fresh | Original scripts 00–05 and fictional seed | 52 records. Two migration runs leave all rows identical. |
| active | Earlier schema with the status-only check and one active enrollment | Add the column with NULL, apply zero dates and validate the combined check. |
| closed | Earlier schema with one active, one withdrawn and one completed enrollment plus dependent records | Report missing dates. Reject mismatched IDs, backdated ends and conflicts with attendance, results or billing. Apply the two documented fixture dates, including events on the final day. Reject overwriting an existing end date. |

The two legacy cases construct an older copy of script 01 in memory. They also inject a test-only error just before commit and assert that the schema, status check and original rows survive rollback. The successful run uses the original migration with the verified input block populated only for the closed fixture. Every scenario checks the database guard, rejects an end date on an active enrollment, runs the schema checks and compares all original stored fields. A passing test exits with code 0 and prints the object inventory. Assertions and SQL failures stop the test.

## ERD reproduction

The source is [ERD.mmd](../docs/diagrams/source/ERD.mmd). The included PNG was rendered from that file with Mermaid 11.17.2 at 2× scale. With Mermaid CLI available as a development tool, this equivalent export runs from the project root.

~~~text
mmdc -i docs/diagrams/source/ERD.mmd -o docs/diagrams/preview/erd.png -w 3200 -H 2200 -s 2 -b white
~~~

Check all 12 table names, 66 attributes, 13 relationships, PK/FK labels, joint uniqueness groups A–C and the inclusive end date against the [dictionary](../docs/Planning-baseline.md#28-data-dictionary). Diagram layout may vary with renderer and font versions.
