/*
  Name: NKUBITO Solomon Nobel
  Student ID: 20252SEN276
  Group: C
  Project: AgriTrack (nkubito_20252SEN276_agriTrack)
  Container: C_20252SEN276_SOLOMON_AGRI_DB
  Script: plsql/analytics/02_ana_member_yield_ranking.sql
*/

WITH member_totals AS (
    SELECT m.member_id,
           m.member_alias,
           m.coop_id,
           pkg_agritrack.get_member_total_yield(m.member_id) AS total_yield_kg,
           COUNT(hd.delivery_id) AS delivery_count
    FROM   member m
    LEFT JOIN harvest_delivery hd
           ON hd.member_id = m.member_id
    GROUP  BY m.member_id,
              m.member_alias,
              m.coop_id
)
SELECT member_id,
       member_alias,
       coop_id,
       delivery_count,
       total_yield_kg,
       DENSE_RANK() OVER (ORDER BY total_yield_kg DESC, member_id ASC) AS yield_rank,
       SUM(total_yield_kg) OVER (ORDER BY total_yield_kg DESC, member_id ASC) AS cumulative_yield_kg,
       CASE
           WHEN SUM(total_yield_kg) OVER () > 0
               THEN ROUND((total_yield_kg / SUM(total_yield_kg) OVER ()) * 100, 2)
           ELSE 0
       END AS yield_share_pct
FROM   member_totals
ORDER  BY yield_rank,
          member_id;