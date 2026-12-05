/*
  Name: NKUBITO Solomon Nobel
  Student ID: 20252SEN276
  Group: C
  Project: AgriTrack (nkubito_20252SEN276_agriTrack)
  Container: C_20252SEN276_SOLOMON_AGRI_DB
  Script: plsql/analytics/03_ana_delivery_input_intensity.sql
*/

SELECT hd.delivery_id,
       hd.season_code,
       hd.coop_id,
       hd.member_id,
       cr.crop_name,
       hd.quality_grade,
       hd.harvest_qty_kg AS gross_harvest_kg,
       pkg_agritrack.calc_net_yield(hd.harvest_qty_kg) AS net_harvest_kg,
       ROUND(NVL(SUM(di.applied_qty_kg), 0), 2) AS total_input_kg,
       pkg_agritrack.calc_input_intensity(NVL(SUM(di.applied_qty_kg), 0), hd.harvest_qty_kg) AS input_kg_per_harvest_kg,
       pkg_agritrack.calc_delivery_value(hd.harvest_qty_kg, hd.crop_id) AS gross_value_rwf,
       AVG(pkg_agritrack.calc_delivery_value(hd.harvest_qty_kg, hd.crop_id)) OVER (PARTITION BY hd.season_code) AS avg_season_value_rwf
FROM   harvest_delivery hd
JOIN   crop cr
       ON cr.crop_id = hd.crop_id
LEFT JOIN delivery_input di
       ON di.delivery_id = hd.delivery_id
GROUP  BY hd.delivery_id,
          hd.season_code,
          hd.coop_id,
          hd.member_id,
          cr.crop_name,
          hd.quality_grade,
          hd.harvest_qty_kg,
          hd.crop_id
ORDER  BY hd.delivery_id DESC;