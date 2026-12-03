/*
  Name: NKUBITO Solomon Nobel
  Student ID: 20252SEN276
  Group: Group C
  Project Name: AgriTrack
  Script: 05_verify_pdb_setup.sql
*/

WHENEVER SQLERROR CONTINUE

-- 1. Check CDB archive log mode
ALTER SESSION SET CONTAINER = CDB$ROOT;
SELECT log_mode, open_mode
FROM v$database;

-- 2. Switch into the AgriTrack PDB and verify status
ALTER SESSION SET CONTAINER = c_20252sen276_solomon_agri_db;
SHOW CON_NAME;

SELECT con_id, name, open_mode
FROM v$pdbs
WHERE name = 'C_20252SEN276_SOLOMON_AGRI_DB';

-- 3. Verify SOLOMON_ADMIN user and granted roles
SELECT username, account_status, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = 'SOLOMON_ADMIN';

SELECT grantee, granted_role
FROM dba_role_privs
WHERE grantee = 'SOLOMON_ADMIN'
ORDER BY granted_role;

-- 4. Verify AgriTrack tablespaces and quotas
SELECT tablespace_name, contents, status
FROM dba_tablespaces
WHERE tablespace_name IN ('AGRI_DATA', 'AGRI_IDX', 'AGRI_TEMP')
ORDER BY tablespace_name;

SELECT tablespace_name, max_bytes
FROM dba_ts_quotas
WHERE username = 'SOLOMON_ADMIN'
ORDER BY tablespace_name;