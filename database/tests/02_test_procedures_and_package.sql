/*
  Name: NKUBITO Solomon Nobel
  Student ID: 20252SEN276
  Group: C
  Project: AgriTrack (nkubito_20252SEN276_agriTrack)
  Container: C_20252SEN276_SOLOMON_AGRI_DB
  Script: tests/02_test_procedures_and_package.sql
*/

SET SERVEROUTPUT ON;
PROMPT === 02. Testing Procedures and pkg_agritrack ===

DECLARE
    v_coop_id       pkg_agritrack.t_coop_id;
    v_member_id     pkg_agritrack.t_member_id;
    v_crop_id       pkg_agritrack.t_crop_id;
    v_input_id      pkg_agritrack.t_input_id;
    v_delivery_id   pkg_agritrack.t_delivery_id;
    v_val_rwf       NUMBER;
    v_total_applied pkg_agritrack.t_applied_qty;
    v_intensity     NUMBER;
    v_prev_grade    pkg_agritrack.t_quality_grade;
    v_net_qty       NUMBER;
    v_deliv_cnt     NUMBER;
    v_gross_kg      NUMBER;
    v_gross_val     NUMBER;
BEGIN
    MERGE INTO season s
    USING (SELECT '2026A_TEST' AS season_code, 'Test Season 2026 A' AS season_name FROM dual) src
    ON (s.season_code = src.season_code)
    WHEN NOT MATCHED THEN INSERT (season_code, season_name) VALUES (src.season_code, src.season_name);

    SELECT MIN(coop_id)   INTO v_coop_id   FROM cooperative;
    SELECT MIN(member_id) INTO v_member_id FROM member;
    SELECT MIN(crop_id)   INTO v_crop_id   FROM crop;
    SELECT MIN(input_id)  INTO v_input_id  FROM input_item;

    -- Record harvest delivery via package
    pkg_agritrack.record_harvest_delivery(
        p_coop_id         => v_coop_id,
        p_member_id       => v_member_id,
        p_season_code     => '2026A_TEST',
        p_crop_id         => v_crop_id,
        p_harvest_qty_kg  => 150,
        p_quality_grade   => 'STANDARD',
        p_out_delivery_id => v_delivery_id,
        p_out_value_rwf   => v_val_rwf
    );
    DBMS_OUTPUT.PUT_LINE('PASS record_harvest_delivery id=' || v_delivery_id || ', val_rwf=' || v_val_rwf);

    -- Attach input if input_item rows exist
    IF v_input_id IS NOT NULL THEN
        pkg_agritrack.attach_delivery_input(
            p_delivery_id       => v_delivery_id,
            p_input_id          => v_input_id,
            p_applied_qty_kg    => 7.5,
            p_out_total_applied => v_total_applied,
            p_out_intensity     => v_intensity
        );
        DBMS_OUTPUT.PUT_LINE('PASS attach_delivery_input applied=' || v_total_applied || ', intensity=' || v_intensity);
    END IF;

    -- Update grade and check net yield
    pkg_agritrack.update_delivery_grade(
        p_delivery_id    => v_delivery_id,
        p_new_grade      => 'GRADE_A',
        p_out_prev_grade => v_prev_grade,
        p_out_net_qty_kg => v_net_qty
    );
    DBMS_OUTPUT.PUT_LINE('PASS update_delivery_grade prev=' || v_prev_grade || ', net_kg=' || v_net_qty);

    -- Close season summary
    pkg_agritrack.close_season_summary(
        p_season_code        => '2026A_TEST',
        p_out_delivery_count => v_deliv_cnt,
        p_out_gross_qty_kg   => v_gross_kg,
        p_out_net_qty_kg     => v_net_qty,
        p_out_gross_val_rwf  => v_gross_val
    );
    DBMS_OUTPUT.PUT_LINE('PASS close_season_summary cnt=' || v_deliv_cnt || ', gross_kg=' || v_gross_kg || ', val_rwf=' || v_gross_val);

    -- Invalid grade error check
    BEGIN
        pkg_agritrack.update_delivery_grade(
            p_delivery_id    => v_delivery_id,
            p_new_grade      => 'INVALID_GRADE',
            p_out_prev_grade => v_prev_grade,
            p_out_net_qty_kg => v_net_qty
        );
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('PASS invalid grade caught SQLCODE=' || SQLCODE);
    END;
END;
/
ROLLBACK;
PROMPT === Test rows rolled back cleanly ===