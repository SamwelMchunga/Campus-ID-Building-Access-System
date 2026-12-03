# Campus ID Building Access System

A MySQL classroom project by Samwel Mchunga modeling campus cardholders, ID cards, buildings, access permissions, and simulated scan records.

## Included

- Five related tables with primary and foreign keys, validation constraints, and an index limiting each cardholder to one Active card.
- Fictional sample data: 5 cardholders, 6 cards, 5 buildings, 7 permissions, and 10 scans.
- Reports for building activity, denied scans, and current building permissions.
- [Project document](docs/Campus%20ID%20Building%20Access%20System%201.docx) covering business rules, normalization, SQL, and report design.

![Campus ID Building Access System — Lucidchart ERD](docs/campus-access-lucidchart-erd.png)

## Run in MySQL Workbench

1. Connect to MySQL 8.0.16 or newer with permission to create a database.
2. Open and execute [sql/01_setup.sql](sql/01_setup.sql) once on a server where `campus_access_class_project` does not already exist. It creates and selects that database; it does not drop an existing database. Stop on errors rather than continuing against an existing schema.
3. Open [sql/02_reports.sql](sql/02_reports.sql). Adjust the building and date variables, then execute the desired report block.

Report dates include the start and exclude the end. The sample activity and denial reports use November 1, 2026. The current-permissions report uses `NOW()` and therefore changes over time. For a repeatable Library demonstration, replace its `SET @ReportTime = NOW();` with `SET @ReportTime = '2026-11-01 09:00:00';` (two permission records). All timestamps use the same assumed local campus time; no timezone conversion is implemented.

## Expected demonstration results

The setup queries return table counts of 5, 6, 5, 7, and 10 respectively, five effective card/building combinations at the fixed demonstration time, and five granted plus five denied scans. The detailed Library activity report returns five attempts: two granted and three denied. Unknown credentials remain visible through LEFT JOINs.

## Validation evidence

The `validation` directory contains previously saved results for eleven constraint tests and a zero-mismatch sample-decision check, recovered from the original project working files. These are historical records, not a new test run of this publication package. The eleven original test statements are included in [validation/constraint-tests.sql](validation/constraint-tests.sql); run each block separately in a disposable database and execute ROLLBACK after every test, including expected errors. The document reports testing on MySQL 8.0.46. Run [sql/03_check_sample_decisions.sql](sql/03_check_sample_decisions.sql) after setup to repeat the sample decision comparison; expect zero mismatches on unchanged sample data. This comparison uses current card/permission state and is not an audit of historical state changes.

## Scope and document versions

This is a database demonstration, not a deployed door-access application. Sample people, emails, credentials, permissions, and scans are fictional. Campus/building names are contextual references; this project does not describe operational campus access arrangements.

The database enforces record structure and relationships. A future application must verify scanned credentials and effective permissions, restrict staff access, and record decisions. Logs are not immutable, and overlapping permission windows are allowed.

The project document includes the same Lucidchart ERD shown above. Its embedded SQL uses `Student Center` and directional campus locations; the standalone setup uses `Student Union` and `McNichols Campus`. Some retained screenshots reflect earlier building labels. Use the standalone SQL as the runnable schema reference and the Lucidchart ERD above as the relationship diagram. The detailed reports are extracted from the document's Project Part 5.
