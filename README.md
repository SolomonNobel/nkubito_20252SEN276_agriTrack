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
