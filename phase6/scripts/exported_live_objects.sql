SQL> 
SQL> SELECT 'CREATE SEQUENCE solomon_admin.seq_dml_audit_log START WITH 1 INCREMENT BY 1 NOCACHE;'
  2  FROM   dual;
CREATE SEQUENCE solomon_admin.seq_dml_audit_log START WITH 1 INCREMENT BY 1 NOCACHE;
SQL> 
SQL> SELECT 'CREATE OR REPLACE ' || text
  2  FROM   all_source
  3  WHERE  owner = 'SOLOMON_ADMIN'
  4    AND  name  IN (
  5             'PRC_LOG_DML_AUDIT',
  6             'FNC_IS_DML_RESTRICTED',
  7             'TRG_HOLIDAYS_DML_GUARD',
  8             'TRG_STG_HARVEST_COMPOUND'
  9         )
 10  ORDER  BY name, type, line;
CREATE OR REPLACE FUNCTION fnc_is_dml_restricted (
CREATE OR REPLACE     p_check_date IN DATE DEFAULT TRUNC(SYSDATE),
CREATE OR REPLACE     p_reason_out OUT VARCHAR2
CREATE OR REPLACE ) RETURN VARCHAR2
CREATE OR REPLACE IS
CREATE OR REPLACE     v_target_date      DATE := TRUNC(p_check_date);
CREATE OR REPLACE     v_day_abbr         VARCHAR2(10);
CREATE OR REPLACE     v_next_month_start DATE;
CREATE OR REPLACE     v_next_month_end   DATE;
CREATE OR REPLACE     v_holiday_count    PLS_INTEGER := 0;
CREATE OR REPLACE     v_holiday_names    VARCHAR2(300);
CREATE OR REPLACE BEGIN
CREATE OR REPLACE     p_reason_out := NULL;
CREATE OR REPLACE     v_day_abbr := UPPER(TO_CHAR(v_target_date, 'DY', 'NLS_DATE_LANGUAGE=AMERICAN'));
CREATE OR REPLACE     IF v_day_abbr IN ('MON', 'TUE', 'WED', 'THU', 'FRI') THEN
CREATE OR REPLACE         p_reason_out := 'DML blocked: ' || TO_CHAR(v_target_date, 'YYYY-MM-DD') ||
CREATE OR REPLACE                         ' is a weekday (' || v_day_abbr || ').';
CREATE OR REPLACE         RETURN 'Y';
CREATE OR REPLACE     END IF;
CREATE OR REPLACE
CREATE OR REPLACE     v_next_month_start := TRUNC(ADD_MONTHS(v_target_date, 1), 'MM');
CREATE OR REPLACE     v_next_month_end   := LAST_DAY(ADD_MONTHS(v_target_date, 1));
CREATE OR REPLACE
CREATE OR REPLACE     SELECT COUNT(*),
CREATE OR REPLACE            SUBSTR(
CREATE OR REPLACE                LISTAGG(holiday_name || ' (' || TO_CHAR(holiday_date, 'YYYY-MM-DD') || ')', '; ')
CREATE OR REPLACE                    WITHIN GROUP (ORDER BY holiday_date),
CREATE OR REPLACE                1, 300
CREATE OR REPLACE            )
CREATE OR REPLACE     INTO   v_holiday_count,
CREATE OR REPLACE            v_holiday_names
CREATE OR REPLACE     FROM   holidays
CREATE OR REPLACE     WHERE  is_active = 'Y'
CREATE OR REPLACE       AND  TRUNC(holiday_date) BETWEEN v_next_month_start AND v_next_month_end;
CREATE OR REPLACE
CREATE OR REPLACE     IF v_holiday_count > 0 THEN
CREATE OR REPLACE         p_reason_out := 'DML blocked: upcoming month (' ||
CREATE OR REPLACE                         TO_CHAR(v_next_month_start, 'MON YYYY') ||
CREATE OR REPLACE                         ') has active holiday(s) in HOLIDAYS: ' ||
CREATE OR REPLACE                         SUBSTR(v_holiday_names, 1, 250) || '.';
CREATE OR REPLACE         RETURN 'Y';
CREATE OR REPLACE     END IF;
CREATE OR REPLACE
CREATE OR REPLACE     p_reason_out := 'DML allowed: ' || TO_CHAR(v_target_date, 'YYYY-MM-DD') ||
CREATE OR REPLACE                     ' is a weekend (' || v_day_abbr ||
CREATE OR REPLACE                     ') and no active holiday exists in upcoming month (' ||
CREATE OR REPLACE                     TO_CHAR(v_next_month_start, 'MON YYYY') || ').';
CREATE OR REPLACE     RETURN 'N';
CREATE OR REPLACE EXCEPTION
CREATE OR REPLACE     WHEN OTHERS THEN
CREATE OR REPLACE         p_reason_out := 'Restriction evaluation error: ' || SQLERRM;
CREATE OR REPLACE         RAISE_APPLICATION_ERROR(-20301, p_reason_out);
CREATE OR REPLACE END fnc_is_dml_restricted;
CREATE OR REPLACE PROCEDURE prc_log_dml_audit (
CREATE OR REPLACE     p_table_name      IN dml_audit_log.table_name%TYPE,
CREATE OR REPLACE     p_dml_operation   IN dml_audit_log.dml_operation%TYPE,
CREATE OR REPLACE     p_decision_status IN dml_audit_log.decision_status%TYPE,
CREATE OR REPLACE     p_reason_message  IN dml_audit_log.reason_message%TYPE,
CREATE OR REPLACE     p_row_key_info    IN dml_audit_log.row_key_info%TYPE DEFAULT NULL
CREATE OR REPLACE )
CREATE OR REPLACE IS
CREATE OR REPLACE     PRAGMA AUTONOMOUS_TRANSACTION;
CREATE OR REPLACE BEGIN
CREATE OR REPLACE     INSERT INTO dml_audit_log (
CREATE OR REPLACE         audit_id, db_username, session_user, event_ts, table_name,
CREATE OR REPLACE         dml_operation, decision_status, reason_message, row_key_info
CREATE OR REPLACE     )
CREATE OR REPLACE     VALUES (
CREATE OR REPLACE         seq_dml_audit_log.NEXTVAL,
CREATE OR REPLACE         SYS_CONTEXT('USERENV', 'CURRENT_USER'),
CREATE OR REPLACE         SYS_CONTEXT('USERENV', 'SESSION_USER'),
CREATE OR REPLACE         SYSTIMESTAMP,
CREATE OR REPLACE         UPPER(p_table_name),
CREATE OR REPLACE         UPPER(p_dml_operation),
CREATE OR REPLACE         UPPER(p_decision_status),
CREATE OR REPLACE         SUBSTR(p_reason_message, 1, 400),
CREATE OR REPLACE         SUBSTR(p_row_key_info, 1, 200)
CREATE OR REPLACE     );
CREATE OR REPLACE     COMMIT;
CREATE OR REPLACE EXCEPTION
CREATE OR REPLACE     WHEN OTHERS THEN
CREATE OR REPLACE         ROLLBACK;
CREATE OR REPLACE         RAISE;
CREATE OR REPLACE END prc_log_dml_audit;
CREATE OR REPLACE TRIGGER trg_holidays_dml_guard
CREATE OR REPLACE BEFORE INSERT OR UPDATE OR DELETE ON holidays
CREATE OR REPLACE DECLARE
CREATE OR REPLACE     v_restricted VARCHAR2(1);
CREATE OR REPLACE     v_reason     VARCHAR2(400);
CREATE OR REPLACE     v_op         VARCHAR2(10);
CREATE OR REPLACE BEGIN
CREATE OR REPLACE     v_op := CASE
CREATE OR REPLACE                 WHEN INSERTING THEN 'INSERT'
CREATE OR REPLACE                 WHEN UPDATING  THEN 'UPDATE'
CREATE OR REPLACE                 WHEN DELETING  THEN 'DELETE'
CREATE OR REPLACE             END;
CREATE OR REPLACE     v_restricted := fnc_is_dml_restricted(TRUNC(SYSDATE), v_reason);
CREATE OR REPLACE     IF v_restricted = 'Y' THEN
CREATE OR REPLACE         prc_log_dml_audit('HOLIDAYS', v_op, 'DENIED', v_reason, 'STATEMENT_LEVEL');
CREATE OR REPLACE         RAISE_APPLICATION_ERROR(-20310, v_reason);
CREATE OR REPLACE     ELSE
CREATE OR REPLACE         prc_log_dml_audit('HOLIDAYS', v_op, 'ALLOWED', v_reason, 'STATEMENT_LEVEL');
CREATE OR REPLACE     END IF;
CREATE OR REPLACE END trg_holidays_dml_guard;
CREATE OR REPLACE TRIGGER trg_stg_harvest_compound
CREATE OR REPLACE FOR INSERT OR UPDATE OR DELETE ON stg_harvest_data
CREATE OR REPLACE COMPOUND TRIGGER
CREATE OR REPLACE     TYPE t_row_keys IS TABLE OF VARCHAR2(200) INDEX BY PLS_INTEGER;
CREATE OR REPLACE     g_row_keys      t_row_keys;
CREATE OR REPLACE     g_dml_op        VARCHAR2(10);
CREATE OR REPLACE     g_is_restricted VARCHAR2(1);
CREATE OR REPLACE     g_reason_msg    VARCHAR2(400);
CREATE OR REPLACE     g_rows_touched  PLS_INTEGER := 0;
CREATE OR REPLACE
CREATE OR REPLACE BEFORE STATEMENT IS
CREATE OR REPLACE BEGIN
CREATE OR REPLACE     g_row_keys.DELETE;
CREATE OR REPLACE     g_rows_touched := 0;
CREATE OR REPLACE     g_dml_op := CASE
CREATE OR REPLACE                     WHEN INSERTING THEN 'INSERT'
CREATE OR REPLACE                     WHEN UPDATING  THEN 'UPDATE'
CREATE OR REPLACE                     WHEN DELETING  THEN 'DELETE'
CREATE OR REPLACE                 END;
CREATE OR REPLACE     g_is_restricted := fnc_is_dml_restricted(TRUNC(SYSDATE), g_reason_msg);
CREATE OR REPLACE     IF g_is_restricted = 'Y' THEN
CREATE OR REPLACE         prc_log_dml_audit('STG_HARVEST_DATA', g_dml_op, 'DENIED', g_reason_msg, 'BEFORE_STATEMENT');
CREATE OR REPLACE         RAISE_APPLICATION_ERROR(-20320, g_reason_msg);
CREATE OR REPLACE     END IF;
CREATE OR REPLACE END BEFORE STATEMENT;
CREATE OR REPLACE
CREATE OR REPLACE AFTER EACH ROW IS
CREATE OR REPLACE BEGIN
CREATE OR REPLACE     g_rows_touched := g_rows_touched + 1;
CREATE OR REPLACE     g_row_keys(g_rows_touched) := CASE
CREATE OR REPLACE                                     WHEN INSERTING THEN 'NEW_ROW#'
CREATE OR REPLACE                                     WHEN UPDATING  THEN 'UPD_ROW#'
CREATE OR REPLACE                                     WHEN DELETING  THEN 'DEL_ROW#'
CREATE OR REPLACE                                  END || g_rows_touched;
CREATE OR REPLACE END AFTER EACH ROW;
CREATE OR REPLACE
CREATE OR REPLACE AFTER STATEMENT IS
CREATE OR REPLACE     v_sample_keys VARCHAR2(200);
CREATE OR REPLACE BEGIN
CREATE OR REPLACE     IF g_rows_touched = 0 THEN
CREATE OR REPLACE         v_sample_keys := '0 rows matched';
CREATE OR REPLACE     ELSIF g_rows_touched = 1 THEN
CREATE OR REPLACE         v_sample_keys := g_row_keys(1);
CREATE OR REPLACE     ELSE
CREATE OR REPLACE         v_sample_keys := SUBSTR(g_row_keys(1) || ' .. ' || g_row_keys(g_rows_touched) ||
CREATE OR REPLACE                                 ' (' || g_rows_touched || ' rows)', 1, 200);
CREATE OR REPLACE     END IF;
CREATE OR REPLACE     prc_log_dml_audit('STG_HARVEST_DATA', g_dml_op, 'ALLOWED', g_reason_msg, v_sample_keys);
CREATE OR REPLACE END AFTER STATEMENT;
CREATE OR REPLACE END trg_stg_harvest_compound;
SQL> 
SQL> SPOOL OFF
