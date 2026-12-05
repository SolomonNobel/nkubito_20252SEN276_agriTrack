/*
  Name: NKUBITO Solomon Nobel
  Student ID: 20252SEN276
  Group: C
  Project: AgriTrack (nkubito_20252SEN276_agriTrack)
  Container: C_20252SEN276_SOLOMON_AGRI_DB
  Script: tests/03_test_analytics.sql
*/

PROMPT === 03. Checking Invalid Objects & Running Analytics Queries ===

SELECT object_name,
       object_type,
       status
FROM   user_objects
WHERE  status <> 'VALID'
ORDER  BY object_type,
          object_name;

@C:\Users\Hello\Desktop\nkubito_20252SEN276_agriTrack\plsql\analytics\01_ana_cooperative_season_summary.sql
@C:\Users\Hello\Desktop\nkubito_20252SEN276_agriTrack\plsql\analytics\02_ana_member_yield_ranking.sql
@C:\Users\Hello\Desktop\nkubito_20252SEN276_agriTrack\plsql\analytics\03_ana_delivery_input_intensity.sql