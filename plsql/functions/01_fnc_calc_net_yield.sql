/*
  Name: NKUBITO Solomon Nobel
  Student ID: 20252SEN276
  Group: C
  Project: AgriTrack (nkubito_20252SEN276_agriTrack)
  Container: C_20252SEN276_SOLOMON_AGRI_DB
  Script: plsql/functions/01_fnc_calc_net_yield.sql
*/

CREATE OR REPLACE FUNCTION fnc_calc_net_yield (
    p_gross_qty_kg IN harvest_delivery.harvest_qty_kg%TYPE,
    p_loss_pct     IN NUMBER DEFAULT 5
) RETURN NUMBER IS
    v_net_qty_kg NUMBER(12, 2);
    e_invalid_qty  EXCEPTION;
    e_invalid_loss EXCEPTION;
BEGIN
    IF p_gross_qty_kg IS NULL OR p_gross_qty_kg < 0 THEN
        RAISE e_invalid_qty;
    END IF;

    IF p_loss_pct IS NULL OR p_loss_pct < 0 OR p_loss_pct >= 100 THEN
        RAISE e_invalid_loss;
    END IF;

    v_net_qty_kg := ROUND(p_gross_qty_kg * (1 - (p_loss_pct / 100)), 2);
    RETURN v_net_qty_kg;
EXCEPTION
    WHEN e_invalid_qty THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'Invalid gross harvest quantity: must be a non-negative number.'
        );
    WHEN e_invalid_loss THEN
        RAISE_APPLICATION_ERROR(
            -20002,
            'Invalid loss percentage: must be between 0 (inclusive) and 100 (exclusive).'
        );
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(
            -20003,
            'Numeric conversion error while calculating net harvest yield.'
        );
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(
            -20099,
            'Unexpected error in fnc_calc_net_yield: ' || SQLERRM
        );
END fnc_calc_net_yield;
/
SHOW ERRORS FUNCTION fnc_calc_net_yield;