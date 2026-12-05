# nkubito_20252SEN276_agriTrack
Cooperative Crop Input and Harvest Tracker

**Student:** NKUBITO Solomon Nobel (`20252SEN276`)  
**Target Database:** `C_20252SEN276_SOLOMON_AGRI_DB` on service `orcl`

---

## Phase I - Business Process Modeling

1. Selected Business Process
- Process Name: Subsidized Input Distribution and Quota Verification
- Description: A core operational process within agricultural cooperatives that manages smallholder farmer requests for subsidized seeds and fertilizers, performs automated database quota and stock validations, logs distribution transactions in real time, and updates regional analytics dashboards.

2. Modeling Tool Used
- Tool: draw.io (diagrams.net)

3. Published Diagram Link
- Interactive Diagram URL: [View Subsidized Input Distribution Process Diagram](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&highlight=0000ff&edit=_blank&layers=1&nav=1&dark=auto#G17auaTHwwnr9TOmB5m2W4eXltoUbUUGoX)

4. Documentation & Explanation
- Supporting Explanation Document: `docs/business process/business_process_explanation.pdf`
- Diagram PDF Backup: `docs/business process/business_process_diagram.pdf`

---

## Phase II - Data Modeling & Normalization

1. Dataset & Generation Script
- Generator & Audit Script: `generate_and_audit.py`
- Raw Harvest & Input Dataset: `data/raw/harvest_data.csv`
- Dataset Documentation Card: `data/dataset_card.md`

2. Normalization & Logical Design
- Normalization Documentation (UNF to 3NF): `docs/design/normalization.md`
- Data Dictionary: `docs/design/data_dictionary.md`

3. Entity-Relationship Diagrams
- ERD Image: `docs/design/erd.png`
- Draw.io ERD Export: `docs/design/erd.drawio.png`

---

## Phase III - Schema & Database Objects

1. DDL Scripts
- Table Creation Script: `database/ddl/01_create_tables.sql`
- Constraints Script: `database/ddl/02_constraints.sql`
- Indexes Script: `database/ddl/03_indexes.sql`
- Views Script: `database/ddl/04_views.sql`

2. Staging Load & Log
- Staging Load Script: `database/dml/05_staging_load.sql`
- Staging Load Log: `database/dml/load_stg.log`

---

## Phase IV - ETL Loading, Testing & Verification

1. ETL Cleaning & Target Load Scripts
- Data Cleaning Script: `database/dml/06_clean.sql`
- Target Table Load Script: `database/dml/07_load_tables.sql`

2. Integrity, Cascade & Validation Scripts
- Constraint Verification Script: `database/tests/08_constraint_tests.sql`
- Cascade & Referential Behavior Script: `database/tests/09_cascade_tests.sql`
- Final Validation Script: `database/tests/10_validation.sql`
- Test Results Log: `database/tests/08_09_test_results.log`

3. Execution Log & Visual Evidence
- SQL*Plus Execution Spool Log: `docs/phase4_execution.log`
- Validation Status Screenshot: `screenshots/phase4/phase4_validation_status.png`

4. Verification Results & Progress
- Row counts across `STG_HARVEST_DATA` and target tables: `[Paste exact counts from your query]`
- Leftover test records from `08_constraint_tests.sql` and `09_cascade_tests.sql`: `0`
- View and index status in `C_20252SEN276_SOLOMON_AGRI_DB`: `[Paste status, e.g., All views and indexes VALID]`
- Completed so far: Drafted Phase I–IV sections, committed project files, and pushed updates to `origin/main`.
- Remaining: Fill in final query counts above, confirm screenshot filename matches `phase4_validation_status.png`, and push the final commit.

# Phase V Design Document — AgriTrack (`nkubito_20252SEN276_agriTrack`)

**Student:** NKUBITO Solomon Nobel  
**Student ID:** 20252SEN276  
**Course:** INSY 8311 - Database Development with PL/SQL  
**Target PDB:** `C_20252SEN276_SOLOMON_AGRI_DB` (Service: `orcl`)

---

## 1. Business Problems & Database Placement
- **Procedures:**
  1. `prc_record_input_distribution` (`IN` farmer/input/qty/season, `OUT` distribution ID & remaining quota): Logs subsidized seed/fertilizer distribution while checking quota and stock.
  2. `prc_record_harvest_yield` (`IN` farmer/season/quantity, `IN OUT` running verified harvest total): Records farmer harvest deliveries and updates cumulative seasonal yield.
  3. `prc_adjust_farmer_quota` (`IN` farmer ID, `IN OUT` quota adjustment amount, `OUT` new quota balance): Applies approved quota adjustments and returns the updated balance.
  4. `prc_process_batch_allocations` (`IN` season/cooperative filter, `OUT` processed count): Uses an explicit cursor with `BULK COLLECT` and `FORALL` to process pending allocations efficiently.
- **Functions:**
  1. `fnc_calc_net_yield` (Calculation): Computes net usable harvest/input quantity after loss/deductions.
  2. `fnc_validate_quota_request` (Validation): Checks whether a requested input quantity fits within a farmer's available quota and stock.
  3. `fnc_get_farmer_quota` (Lookup): Retrieves a farmer's current available quota for a given season.
  4. `fnc_calc_input_utilization_pct` (Calculation): Computes percentage of allocated inputs utilized/accounted for.
- **Why logic lives in the database:** Keeping quota checks, yield math, and transactional updates inside Oracle ensures every caller (SQL*Plus, batch jobs, or future apps) enforces the exact same rules consistently with fewer network round-trips during bulk runs.

## 2. Resilience to Column Type or Size Changes
- Declare variables and parameters using `%TYPE` (e.g., `v_quota farmers.quota_kg%TYPE`) and cursor/table `%ROWTYPE` anchors instead of hardcoded lengths like `VARCHAR2(20)` or `NUMBER(8,2)`. If a column widens or changes precision in `C_20252SEN276_SOLOMON_AGRI_DB`, anchored declarations adapt automatically.

## 3. Configurable Values vs. Hardcoded Literals
- Avoid scattering magic numbers in procedures. Store tunable rules (such as maximum seasonal quota caps, default loss/moisture factors, or bulk commit thresholds) in package constants or a dedicated parameter/lookup table so business rules can be updated cleanly without rewriting every subprogram.

## 4. Oracle Errors & User-Friendly Messages
- Every procedure and function includes an `EXCEPTION` block handling predefined exceptions (`NO_DATA_FOUND`, `TOO_MANY_ROWS`, `ZERO_DIVIDE`, `VALUE_ERROR`, `DUP_VAL_ON_INDEX`) alongside custom business exceptions and `PRAGMA EXCEPTION_INIT` mappings.
- Invalid business states or failures raise clear messages via `RAISE_APPLICATION_ERROR(-20001..-20999, ...)` or return safe/explicit status details so users see what went wrong and how to fix it instead of raw internal stack noise.

## 5. Transaction Boundaries (`COMMIT`, `ROLLBACK`, `SAVEPOINT`)
- Multi-step operations set a `SAVEPOINT` before risky updates and execute `ROLLBACK TO <savepoint>` (or full `ROLLBACK`) if an error occurs so partial changes never persist.
- Calling/test blocks or top-level batch orchestrators control final `COMMIT` once all steps succeed, while standalone atomic procedures only commit when explicitly designed as self-contained units—documented clearly in each script header.

## 6. Window Functions & Business Decisions
- **Ranking (`DENSE_RANK` / `RANK`):** Ranks farmers or cooperatives by seasonal harvest output to identify top producers, allocate rewards/bonuses, or flag unusual yield spikes for audit.
- **Period Comparison (`LAG` / `LEAD`):** Compares a farmer's or cooperative's current season harvest/input against the previous season to spot yield drops or sudden input demand shifts early.
- **Running Totals (`SUM() OVER`):** Tracks cumulative distributed inputs or harvested tonnage across seasons/dates to monitor budget burn rate and remaining stock capacity.

## 7. Proving Clean Compilation
- After running each script in SQL*Plus connected to `C_20252SEN276_SOLOMON_AGRI_DB`, run queries against `USER_OBJECTS` (verifying `STATUS = 'VALID'`) and `USER_ERRORS` (verifying `0` rows/errors) and capture the output.

## 8. Naming Conventions
- Procedures: `prc_<verb>_<noun>`
- Functions: `fnc_<verb>_<noun>`
- Package: `pkg_agritrack` (spec & body)
- Explicit Cursor: `cur_<name>`
- Exceptions: `e_<name>`
- Parameters: `p_<name>`
- Local Variables: `v_<name>`
- Constants: `c_<name>`
- A consistent naming convention makes code self-documenting, prevents collisions between parameters and column names, and speeds up peer/instructor review.
