-- ============================================================================
-- Author: NKUBITO Solomon Nobel
-- Student ID: 20252SEN276
-- Project: AgriTrack (Cooperative Crop Input and Harvest Tracker)
-- File: database/setup/01_create_pdb.sql
-- Purpose: Create, open, and persist the AgriTrack Pluggable Database
-- ============================================================================

WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK;

ALTER SESSION SET CONTAINER = CDB$ROOT;

CREATE PLUGGABLE DATABASE a_20252sen276_solomon_agri
  ADMIN USER solomon_admin IDENTIFIED BY solomon
  FILE_NAME_CONVERT = (
    'C:\APP\HELLO\PRODUCT\26AI\ORADATA\FREE\PDBSEED\',
    'C:\APP\HELLO\PRODUCT\26AI\ORADATA\FREE\a_20252sen276_solomon_agri\'
  );

ALTER PLUGGABLE DATABASE a_20252sen276_solomon_agri OPEN READ WRITE;
ALTER PLUGGABLE DATABASE a_20252sen276_solomon_agri SAVE STATE;

SHOW PDBS;