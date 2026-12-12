# nkubito_20252SEN276_agriTrack
Cooperative Crop Input and Harvest Tracker

**Student:** NKUBITO Solomon Nobel (`20252SEN276`)  
**Group:** C  
**Target Container (PDB):** `C_20252SEN276_SOLOMON_AGRI_DB` (service `orcl`, schema owner `SYS`)

---

## Phase I — Business Process Modeling

1. **Selected Business Process**
   * **Process Name:** Subsidized Input Distribution and Quota Verification
   * **Description:** Core cooperative workflow managing smallholder farmer requests for subsidized seeds and fertilizers, enforcing database quota and stock checks, logging distributions, and updating harvest and analytics views.
2. **Modeling Tool:** `draw.io` (`diagrams.net`)
3. **Published Diagram Link**
   * Interactive Diagram: [View Subsidized Input Distribution Process Diagram](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&highlight=0000ff&edit=_blank&layers=1&nav=1&dark=auto#G17auaTHwwnr9TOmB5m2W4eXltoUbUUGoX)
4. **Documentation & Exports**
   * Process Explanation: `docs/business process/business_process_explanation.pdf`
   * Diagram PDF Backup: `docs/business process/business_process_diagram.pdf`

---

## Phase II — Data Modeling & Normalization

1. **Dataset & Generation Script**
   * Generator & Audit Script: `generate_and_audit.py`
   * Raw Harvest & Input Dataset: `data/raw/harvest_data.csv`
   * Dataset Documentation Card: `data/dataset_card.md`
2. **Normalization & Logical Design**
   * Normalization Guide (UNF to 3NF): `docs/design/normalization.md`
   * Data Dictionary: `docs/design/data_dictionary.md`
3. **Entity-Relationship Diagrams**
   * ERD Image: `docs/design/erd.png`
   * Draw.io ERD Export: `docs/design/erd.drawio.png`

---

## Phase III — Schema & Database Objects

1. **DDL Scripts**
   * Table Creation: `database/ddl/01_create_tables.sql`
   * Constraints: `database/ddl/02_constraints.sql`
   * Indexes: `database/ddl/03_indexes.sql`
   * Views: `database/ddl/04_views.sql`
2. **Staging Load & Log**
   * Staging Load Script: `database/dml/05_staging_load.sql`
   * Staging Load Log: `database/dml/load_stg.log`

---

## Phase IV — ETL Loading, Testing & Verification

1. **ETL Cleaning & Target Load Scripts**
   * Data Cleaning Script: `database/dml/06_clean.sql`
   * Target Table Load Script: `database/dml/07_load_tables.sql`
2. **Integrity, Cascade & Validation Scripts**
   * Constraint Verification: `database/tests/08_constraint_tests.sql`
   * Cascade & Referential Behavior: `database/tests/09_cascade_tests.sql`
   * Final Validation: `database/tests/10_validation.sql`
   * Test Results Log: `database/tests/08_09_test_results.log`
3. **Execution Log & Visual Evidence**
   * SQL\*Plus Spool Log: `docs/phase4_execution.log`
   * Validation Screenshot: `screenshots/phase4/phase4_validation_status.png`
4. **Verification Results & Checklist**
   * **Row counts across `STG_HARVEST_DATA` and target tables:** `[PASTE EXACT ROW COUNTS FROM QUERY]`
   * **Leftover test records from `08_constraint_tests.sql` and `09_cascade_tests.sql`:** `0` `[CONFIRM AFTER RUNNING CLEANUP/ROLLBACK CHECK]`
   * **View, index, and PL/SQL object status in `C_20252SEN276_SOLOMON_AGRI_DB`:** `[PASTE OBJECT STATUS, e.g., ALL TARGET OBJECTS VALID]`
   * **Remaining before final push:** Fill in the bracketed values above, verify `screenshots/phase4/phase4_validation_status.png` exists, and commit/push to `origin/main`.

---

## Phase V — PL/SQL Programming & Analytics (`plsql/`)

Full object reference and SQL\*Plus run commands are documented in [`plsql/README.md`](plsql/README.md).

### 1. Core Subprograms & `pkg_agritrack`
* **Functions (`plsql/functions/`):**
  * `fnc_calc_net_yield`: Computes net post-harvest yield (`kg`) after loss percentage (default `5.00%`).
  * `fnc_calc_delivery_value`: Computes gross delivery value (`RWF`) from `harvest_qty_kg` and crop unit price.
  * `fnc_get_member_total_yield`: Aggregates total delivered yield (`kg`) for a member, optionally filtered by season.
  * `fnc_calc_input_intensity`: Computes applied input per kilogram of harvest with safe zero-harvest handling.
* **Procedures (`plsql/procedures/`):**
  * `prc_record_harvest_delivery`: Validates foreign keys and harvest weight, inserts into `harvest_delivery`, and returns delivery ID and RWF value.
  * `prc_attach_delivery_input`: Validates delivery and input items, records `delivery_input` quantities, and returns total applied input and intensity.
  * `prc_update_delivery_grade`: Locks the target delivery row, validates `quality_grade`, updates the grade, and returns prior grade and recalculated net yield.
  * `prc_close_season_summary`: Iterates seasonal deliveries via explicit cursor and returns delivery count, gross/net weight, and gross RWF value.
* **Package (`plsql/packages/pkg_agritrack`):** Specification and body grouping constants, `%TYPE` subtypes, validation helpers, calculation functions, and workflow procedures under unified error handling.
* **Why logic lives in the database:** Centralizing validation, yield/value math, row locking, and season rollups in Oracle enforces uniform business rules across SQL\*Plus, batch scripts, and applications while reducing round-trips.

### 2. Design & Engineering Standards
* **Resilience to Schema Changes (`%TYPE` & `%ROWTYPE`):** Parameters, variables, and package subtypes anchor to column and table types so column width or precision updates in `C_20252SEN276_SOLOMON_AGRI_DB` propagate cleanly.
* **Configurable Constants:** Loss bounds and defaults live in package constants (`gc_default_loss_pct`, `gc_max_loss_pct`) and lookup/parameter tables rather than scattered literals.
* **Exception Handling & Error Codes:** Subprograms handle predefined exceptions (`NO_DATA_FOUND`, `TOO_MANY_ROWS`, `ZERO_DIVIDE`, `VALUE_ERROR`, `DUP_VAL_ON_INDEX`) and raise descriptive custom errors via `RAISE_APPLICATION_ERROR` (`-200xx` functions, `-201xx` procedures, `-202xx` package).
* **Transaction Boundaries:** Test scripts (`01_test_functions.sql`, `02_test_procedures_and_package.sql`) end with `ROLLBACK` so synthetic test rows are never committed; transactional procedures use explicit `SAVEPOINT` / `ROLLBACK TO` guards where needed.
* **Analytics & Window Functions (`plsql/analytics/`):**
  * `01_ana_cooperative_season_summary.sql`: Cooperative and season yield and RWF valuation (`LEFT JOIN`, `GROUP BY`, `NVL`, `pkg_agritrack` calculations).
  * `02_ana_member_yield_ranking.sql`: Member yield leaderboard (`CTE`, `DENSE_RANK()`, running `SUM() OVER ()`, yield share).
  * `03_ana_delivery_input_intensity.sql`: Delivery input intensity and seasonal value benchmarks (`AVG() OVER (PARTITION BY season_code)`).
* **Compilation & Test Verification:** After compilation in `C_20252SEN276_SOLOMON_AGRI_DB`, `03_test_analytics.sql` checks `USER_OBJECTS` for any `INVALID` objects (`STATUS <> 'VALID'`) and executes all three analytics queries.
* **Naming Conventions:** Functions `fnc_<name>`, procedures `prc_<name>`, package `pkg_agritrack`, cursors `cur_<name>`, parameters `p_<name>`, local variables `v_<name>`, constants `c_<name>` / `gc_<name>`.

* # Phase VI: PL/SQL Programming, Triggers, and Autonomous Auditing

## Overview
Phase VI implements business-rule restriction logic, statement and compound DML triggers, and autonomous audit logging for the **AgriTrack** cooperative crop input and harvest management database (`nkubito_20252SEN276_agriTrack`). All database objects are deployed and verified in Oracle PDB **`C_20252SEN276_SOLOMON_AGRI_DB`** under schema **`SOLOMON_ADMIN`**.

## Environment & Schema Context
* **Pluggable Database (PDB):** `C_20252SEN276_SOLOMON_AGRI_DB`
* **Schema:** `SOLOMON_ADMIN`
* **Core Monitored & Audit Tables:**
  * `HOLIDAYS` (3 baseline rows)
  * `STG_HARVEST_DATA` (520 baseline rows)
  * `DML_AUDIT_LOG` (9 columns: `audit_id`, `db_username`, `session_user`, `event_ts`, `table_name`, `dml_operation`, `decision_status`, `reason_message`, `row_key_info`)

## Phase VI Database Objects & Status
All five core Phase VI PL/SQL and sequence objects compile cleanly with status **`VALID`**, and both triggers are **`ENABLED`**:

| Object Name | Object Type | Target / Purpose | Status |
| :--- | :--- | :--- | :--- |
| `FNC_IS_DML_RESTRICTED` | `FUNCTION` | Evaluates whether DML operations are restricted under current business rules | `VALID` |
| `PRC_LOG_DML_AUDIT` | `PROCEDURE` | Writes audit records using `PRAGMA AUTONOMOUS_TRANSACTION` and `SEQ_DML_AUDIT_LOG` | `VALID` |
| `SEQ_DML_AUDIT_LOG` | `SEQUENCE` | Generates sequential primary keys (`audit_id`) for `DML_AUDIT_LOG` | `VALID` |
| `TRG_HOLIDAYS_DML_GUARD` | `TRIGGER` | `BEFORE STATEMENT` trigger on `HOLIDAYS` (`INSERT OR UPDATE OR DELETE`) | `VALID` (`ENABLED`) |
| `TRG_STG_HARVEST_COMPOUND` | `TRIGGER` | `COMPOUND` trigger on `STG_HARVEST_DATA` (`INSERT OR UPDATE OR DELETE`) | `VALID` (`ENABLED`) |

## Execution Order & Script Structure
Run the Phase VI scripts in sequence inside SQL\*Plus connected to `C_20252SEN276_SOLOMON_AGRI_DB` (`SOLOMON_ADMIN`):

1. `scripts/01_audit_sequence_and_proc.sql` — Creates/replaces `SEQ_DML_AUDIT_LOG` and the autonomous logging procedure `PRC_LOG_DML_AUDIT`.
2. `scripts/02_restriction_function.sql` — Creates/replaces `FNC_IS_DML_RESTRICTED`.
3. `scripts/03_dml_triggers.sql` — Creates/replaces `TRG_HOLIDAYS_DML_GUARD` and `TRG_STG_HARVEST_COMPOUND`.
4. `scripts/04_verify_phase6_cleanup.sql` — Cleans audit test entries, resets sequence state, checks trigger status, and verifies baseline counts.

> **Dependency Note:** If `04_verify_phase6_cleanup.sql` recreates `SEQ_DML_AUDIT_LOG`, re-run `01_audit_sequence_and_proc.sql` and `03_dml_triggers.sql` afterward so all dependent procedures and triggers remain `VALID` before taking final status screenshots.

## Verification & Screenshots

### 1. Valid Objects & Schema Context (`phase6_01_objects_valid.png`)
Confirms active PDB `C_20252SEN276_SOLOMON_AGRI_DB`, schema `SOLOMON_ADMIN`, and `VALID` status across `FNC_IS_DML_RESTRICTED`, `PRC_LOG_DML_AUDIT`, `SEQ_DML_AUDIT_LOG`, `TRG_HOLIDAYS_DML_GUARD`, and `TRG_STG_HARVEST_COMPOUND`.

![Phase VI Valid Objects](screenshots/phase6_01_objects_valid.png)

### 2. Audit Log & Trigger Verification (`phase6_02_audit_log_check.png`)
Shows post-cleanup table counts (`DML_AUDIT_LOG = 0`, `HOLIDAYS = 3`, `STG_HARVEST_DATA = 520`), both triggers in `ENABLED` state, formatted column display settings, and `DML_AUDIT_LOG` queried cleanly (`no rows selected` after cleanup).

![Phase VI Audit Log Check](screenshots/phase6_02_audit_log_check.png)

### 3. Baseline Row Counts & Trigger State (`phase6_03_baseline_counts.png`)
Confirms exact baseline row counts (`DML_AUDIT_LOG = 0`, `HOLIDAYS = 3`, `STG_HARVEST_DATA = 520`) and `ENABLED` status for `TRG_HOLIDAYS_DML_GUARD` and `TRG_STG_HARVEST_COMPOUND`.

![Phase VI Baseline Counts](screenshots/phase6_03_baseline_counts.png)

**AgriTrack — Phase VII Markdown (Documentation, Innovation and Final Presentation)**

Problem and Objectives

Problem Statement: Rural agricultural cooperatives often track crop input distributions and harvests using manual registers or disconnected spreadsheets, leading to allocation errors, duplicate entries, lack of seasonal/district visibility, and weak auditability over sensitive data changes.

Main Objective: Design and implement an Oracle PL/SQL database solution and interactive console that enforces business and security rules, logs data changes, and surfaces reliable harvest and operational insights.

Specific Objectives:

Normalize and model cooperative input and harvest data into a 3rd Normal Form (3NF) schema with clear documentation.

Provision and populate a dedicated Oracle pluggable database (C_20252SEN276_SOLOMON_AGRI_DB) using repeatable SQL scripts.

Build PL/SQL procedures, functions, packages, cursors, and analytic queries to process business logic and reporting.

Enforce weekday/holiday DML restrictions, privilege controls, bind-variable SQL injection protection, and audit logging.

Deliver an interactive Phase VII console (innovation/app.py) and end-to-end 8-stage pipeline documentation.

Data Source

Dataset: AgriTrack Cooperative Harvest & Input Dataset (staged in STG_HARVEST_DATA alongside HOLIDAYS and reference/operational tables)

Source Link: [Insert Dataset URL]

License: [Insert Dataset License, e.g., CC BY 4.0 / Academic Sample Dataset]

Size: [Insert Dataset Size & Row Counts, e.g., 520 staging harvest rows, 3 holiday rows; exact file size in MB/KB]

Dataset Card: See data/dataset_card.md

Business Process

Modeling Tool: draw.io (diagrams.net)

Published Diagram Link: [Insert Published Phase I Swimlane / Business Process Diagram Link] (also stored under docs/business_process/ as applicable)

Database Design

Entity-Relationship Diagram (ERD): See docs/design/erd.png

Normalization & Data Dictionary: See docs/design/normalization.md and docs/design/data_dictionary.md

How to Run

Run scripts in order from your project root (C:\Users\Hello\Desktop\nkubito_20252SEN276_agriTrack on Windows or the cloned repository directory):

Create Python virtual environment and install dependencies:

python -m venv .venv
# Windows:
.venv\Scripts\activate
# macOS/Linux:
source .venv/bin/activate
pip install -r requirements.txt


Provision the PDB, tablespaces, user, and schema objects (database/setup/):
Connect to your Oracle environment as SYSDBA / DBA and execute the setup scripts in sequence (01_create_pdb.sql through 05_verify.sql), substituting <your_password> where prompted.

Load and clean data (Phase IV):
Run your data loading and cleaning scripts to populate HOLIDAYS, STG_HARVEST_DATA, and core 3NF tables.

Deploy PL/SQL logic, triggers, and security objects (Phases V–VI):
Execute your procedures, functions, packages, and triggers in plsql/ (each starting with the required student/project header).

Run tests and trace verification:
Execute test scripts in tests/ and review TKPROF output in trace/ to verify functionality, security enforcement, and performance.

Launch the Phase VII innovation console:

streamlit run innovation/app.py


Connect to DSN localhost:1521/C_20252SEN276_SOLOMON_AGRI_DB as SOLOMON_ADMIN using <your_password> (never hardcode passwords in code or commits).

PL/SQL, Triggers and Security

Procedures, Functions & Packages: Modular PL/SQL routines handle business operations, calculations, cursor processing, and window-function analytics across cooperative records.

Triggers & Rule Enforcement: DML triggers validate operations against business rules—such as restricting INSERT, UPDATE, or DELETE on weekdays or holidays—returning clear error messages when violated.

Audit Logging (DML_AUDIT_LOG): Allowed and denied actions are recorded with key context (user, timestamp/date, target table, operation, and outcome/status) so denied attempts remain visible even when blocked.

Access Control & SQL Injection Prevention: Database privileges restrict unauthorized users, parameterized bind variables prevent SQL injection in queries, and PL/SQL triggers remain active on the PDB regardless of client tool.

Innovation

Overview: The Phase VII interactive console (innovation/app.py) connects directly to the live Oracle PDB (C_20252SEN276_SOLOMON_AGRI_DB), displays live table counts (HOLIDAYS, STG_HARVEST_DATA, DML_AUDIT_LOG), and supports bind-variable querying and inspection while respecting database-enforced PL/SQL rules.

Tools Used: Python, Streamlit, and Oracle database connectivity (oracledb / SQL layer).

Documentation & Evidence: See innovation/README.md and console screenshots in innovation/screenshots/ / screenshots/.

Data Pipeline, Challenges and Future Work

8-Stage Data Pipeline: See docs/pipeline/data_pipeline.png (also featured on Slide 9 of the final presentation):

Data Source (Phases 0, II): Raw dataset link, license, size, and raw file in data/raw/.

Quality Check & Design (Phase II): Issue counts in data/dataset_card.md, UNF → 3NF normalization, ERD, and data dictionary.

Database (Phase III): Pluggable database C_20252SEN276_SOLOMON_AGRI_DB, SOLOMON_ADMIN user, and tablespaces.

Cleaning & Loading (Phase IV): Type casting, null/duplicate handling, and loading into staging and 3NF tables.

Business Logic (Phase V): PL/SQL procedures, functions, packages, cursors, and window-function analyses.

Rules, Security & Auditing (Phase VI): Allow/deny triggers and DML_AUDIT_LOG auditing.

Innovation (Phase VII): Interactive Streamlit console connected to the PDB reading data and invoking/respecting PL/SQL logic.

Final Results (Phase VII): Live KPIs, filtered views, audit visibility, and operational decisions.

Challenges & Solutions: Handled local environment/pathing setup, Oracle account lockouts (ORA-28000) and listener persistence (LOCAL_LISTENER / PDB open state), column ordering and bind-variable query behavior in the console, and keeping credentials out of source files.

Future Work: Add automated scheduled jobs/alerts (e.g., DBMS_SCHEDULER), expand role-based access views and richer analytics/forecasting, and streamline automated regression test scripts.

References

Oracle Corporation. (2026). Oracle Database PL/SQL Language Reference and Oracle AI Database Documentation. https://docs.oracle.com/

Streamlit Inc. (2026). Streamlit Documentation. https://docs.streamlit.io/

[Add any dataset or course reference entries in APA format]
