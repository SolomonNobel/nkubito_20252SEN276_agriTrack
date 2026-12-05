/*
  Name: NKUBITO Solomon Nobel
  Student ID: 20252SEN276
  Project: AgriTrack (nkubito_20252SEN276_agriTrack)
  Container: C_20252SEN276_SOLOMON_AGRI_DB
  Script: database/ddl/04_views.sql
*/

-- 1. Multi-table reporting view for harvest deliveries
CREATE OR REPLACE VIEW vw_delivery_report AS
SELECT
    hd.delivery_id,
    hd.harvest_date,
    c.coop_name,
    c.district,
    c.sector,
    m.member_alias,
    s.season_code,
    s.season_name,
    cr.crop_name,
    cr.crop_category,
    hd.harvest_qty_kg,
    cr.unit_price_rwf,
    (NVL(hd.harvest_qty_kg, 0) * cr.unit_price_rwf) AS estimated_value_rwf,
    hd.quality_grade
FROM harvest_delivery hd
JOIN cooperative c ON hd.coop_id = c.coop_id
JOIN member m      ON hd.member_id = m.member_id
JOIN season s      ON hd.season_code = s.season_code
JOIN crop cr       ON hd.crop_id = cr.crop_id;

-- 2. Summary view using GROUP BY for seasonal crop performance
CREATE OR REPLACE VIEW vw_season_crop_summary AS
SELECT
    s.season_code,
    s.season_name,
    cr.crop_name,
    cr.crop_category,
    COUNT(hd.delivery_id)                             AS delivery_count,
    SUM(NVL(hd.harvest_qty_kg, 0))                    AS total_harvest_kg,
    SUM(NVL(hd.harvest_qty_kg, 0) * cr.unit_price_rwf) AS total_value_rwf
FROM harvest_delivery hd
JOIN season s ON hd.season_code = s.season_code
JOIN crop cr  ON hd.crop_id = cr.crop_id
GROUP BY s.season_code, s.season_name, cr.crop_name, cr.crop_category;

-- 3. Read-only view protecting reference crop catalog data
CREATE OR REPLACE VIEW vw_crop_catalog_ro AS
SELECT
    crop_id,
    crop_name,
    crop_category,
    unit_price_rwf
FROM crop
WITH READ ONLY;