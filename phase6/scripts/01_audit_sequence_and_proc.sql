ALTER SESSION SET CONTAINER = C_20252SEN276_SOLOMON_AGRI_DB;
ALTER SESSION SET CURRENT_SCHEMA = SOLOMON_ADMIN;

BEGIN
    EXECUTE IMMEDIATE 'DROP SEQUENCE solomon_admin.seq_dml_audit_log';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE <> -2289 THEN RAISE; END IF;
END;
/

CREATE SEQUENCE solomon_admin.seq_dml_audit_log
    START WITH 1
    INCREMENT BY 1
    NOCACHE;

CREATE OR REPLACE PROCEDURE solomon_admin.prc_log_dml_audit (
    p_table_name      IN VARCHAR2,
    p_dml_operation   IN VARCHAR2,
    p_decision_status IN VARCHAR2,
    p_row_key_info    IN VARCHAR2,
    p_reason_message  IN VARCHAR2
)
IS
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    INSERT INTO solomon_admin.dml_audit_log (
        audit_id,
        table_name,
        dml_operation,
        decision_status,
        row_key_info,
        reason_message,
        attempted_by,
        attempted_at
    ) VALUES (
        solomon_admin.seq_dml_audit_log.NEXTVAL,
        p_table_name,
        p_dml_operation,
        p_decision_status,
        p_row_key_info,
        p_reason_message,
        SYS_CONTEXT('USERENV', 'CURRENT_USER'),
        SYSTIMESTAMP
    );

    COMMIT;
END prc_log_dml_audit;
/
SHOW ERRORS