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
