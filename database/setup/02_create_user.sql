-- ============================================================================
-- Author: NKUBITO Solomon Nobel
-- Student ID: 20252SEN276
-- Project: AgriTrack (Cooperative Crop Input and Harvest Tracker)
-- File: database/setup/02_create_user.sql
-- Purpose: Create and grant privileges to solomon_admin inside the PDB
-- ============================================================================

WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK;

ALTER SESSION SET CONTAINER = a_20252sen276_solomon_agri;

DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count
  FROM dba_users
  WHERE username = 'SOLOMON_ADMIN';

  IF v_count = 0 THEN
    EXECUTE IMMEDIATE 'CREATE USER solomon_admin IDENTIFIED BY solomon DEFAULT TABLESPACE USERS TEMPORARY TABLESPACE TEMP';
  END IF;
END;
/

GRANT CONNECT, RESOURCE, DBA TO solomon_admin;
ALTER USER solomon_admin QUOTA UNLIMITED ON USERS;

SELECT username, account_status, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = 'SOLOMON_ADMIN';