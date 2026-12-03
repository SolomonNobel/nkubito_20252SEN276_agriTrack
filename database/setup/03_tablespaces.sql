/*
  Name: NKUBITO Solomon Nobel
  Student ID: 20252SEN276
  Group: Group C
  Project Name: AgriTrack
  Script: 03_tablespaces.sql
*/

WHENEVER SQLERROR CONTINUE

ALTER SESSION SET CONTAINER = c_20252sen276_solomon_agri_db;
SHOW CON_NAME;

CREATE TABLESPACE agri_data
  DATAFILE 'C:\USERS\HELLO\DOWNLOADS\ORADATA\ORCL\C_20252SEN276_SOLOMON_AGRI_DB\agri_data01.dbf'
  SIZE 100M
  AUTOEXTEND ON NEXT 50M MAXSIZE 1G
  EXTENT MANAGEMENT LOCAL
  SEGMENT SPACE MANAGEMENT AUTO;

CREATE TABLESPACE agri_idx
  DATAFILE 'C:\USERS\HELLO\DOWNLOADS\ORADATA\ORCL\C_20252SEN276_SOLOMON_AGRI_DB\agri_idx01.dbf'
  SIZE 50M
  AUTOEXTEND ON NEXT 25M MAXSIZE 500M
  EXTENT MANAGEMENT LOCAL
  SEGMENT SPACE MANAGEMENT AUTO;

CREATE TEMPORARY TABLESPACE agri_temp
  TEMPFILE 'C:\USERS\HELLO\DOWNLOADS\ORADATA\ORCL\C_20252SEN276_SOLOMON_AGRI_DB\agri_temp01.dbf'
  SIZE 50M
  AUTOEXTEND ON NEXT 25M MAXSIZE 500M;

ALTER USER solomon_admin
  DEFAULT TABLESPACE agri_data
  TEMPORARY TABLESPACE agri_temp
  QUOTA UNLIMITED ON agri_data
  QUOTA UNLIMITED ON agri_idx;

SELECT tablespace_name, contents, status
FROM dba_tablespaces
WHERE tablespace_name IN ('AGRI_DATA', 'AGRI_IDX', 'AGRI_TEMP')
ORDER BY tablespace_name;

SELECT tablespace_name, file_name, bytes / 1024 / 1024 AS size_mb, autoextensible
FROM dba_data_files
WHERE tablespace_name IN ('AGRI_DATA', 'AGRI_IDX')
UNION ALL
SELECT tablespace_name, file_name, bytes / 1024 / 1024 AS size_mb, autoextensible
FROM dba_temp_files
WHERE tablespace_name = 'AGRI_TEMP';

SELECT username, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = 'SOLOMON_ADMIN';