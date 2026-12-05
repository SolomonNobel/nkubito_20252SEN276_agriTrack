/*
  Name: NKUBITO Solomon Nobel
  Student ID: 20252SEN276
  Group: C
  Project: AgriTrack (nkubito_20252SEN276_agriTrack)
  Container: C_20252SEN276_SOLOMON_AGRI_DB
  Script: plsql/analytics/01_ana_cooperative_season_summary.sql
*/

SELECT c.coop_id,
       c.coop_name,
       hd.season_code,
       COUNT(hd.delivery_id) AS delivery_count,
       ROUND(NVL(SUM(hd.harvest_qty_kg), 0), 2) AS gross_harvest_kg,
       ROUND(NVL(SUM(pkg_agritrack.calc_net_yield(hd.harvest_qty_kg, pkg_agritrack.gc_default_loss_pct)), 0), 2) AS net_harvest_kg,
       ROUND(NVL(SUM(pkg_agritrack.calc_delivery_value(hd.harvest_qty_kg, hd.crop_id)), 0), 2) AS gross_value_rwf
FROM   cooperative c
LEFT JOIN harvest_delivery hd
       ON hd.coop_id = c.coop_id
GROUP  BY c.coop_id,
          c.coop_name,
          hd.season_code
ORDER  BY gross_value_rwf DESC NULLS LAST,
          c.coop_id;