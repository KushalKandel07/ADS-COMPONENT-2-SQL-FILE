-- =====================================================
-- STEP 2: CORE PACKAGES (Constants, Validation, Audit)
-- Includes DROP statements for safe re-run
-- =====================================================

-- ===============================
-- DROP EXISTING PACKAGES (SAFETY)
-- ===============================
DROP PACKAGE pkg_dp_audit;
DROP PACKAGE pkg_dp_validation;
DROP PACKAGE pkg_dp_const;

-- ===============================
-- PACKAGE 1: CONSTANTS
-- ===============================
CREATE OR REPLACE PACKAGE pkg_dp_const AS
    c_table_fact_witness CONSTANT VARCHAR2(30) := 'FACT_CRIME_WITNESS';

    c_action_insert CONSTANT VARCHAR2(10) := 'INSERT';
    c_action_update CONSTANT VARCHAR2(10) := 'UPDATE';
    c_action_delete CONSTANT VARCHAR2(10) := 'DELETE';

    c_yes CONSTANT NUMBER(1) := 1;
    c_no  CONSTANT NUMBER(1) := 0;
END pkg_dp_const;
/
SHOW ERRORS;


-- ===============================
-- PACKAGE 2: VALIDATION / STANDARDIZATION
-- ===============================
CREATE OR REPLACE PACKAGE pkg_dp_validation AS

    PROCEDURE pr_standardize_fact_witness (
        p_witness_count IN OUT NUMBER,
        p_has_witness   IN OUT NUMBER,
        p_is_closed     IN OUT NUMBER,
        p_reported_date IN OUT DATE,
        p_closed_date   IN OUT DATE
    );

    FUNCTION fn_is_positive_or_zero(p_value IN NUMBER) RETURN NUMBER;

END pkg_dp_validation;
/
SHOW ERRORS;


CREATE OR REPLACE PACKAGE BODY pkg_dp_validation AS

    FUNCTION fn_is_positive_or_zero(p_value IN NUMBER) RETURN NUMBER IS
    BEGIN
        IF p_value IS NULL THEN
            RETURN pkg_dp_const.c_yes;
        ELSIF p_value < 0 THEN
            RETURN pkg_dp_const.c_no;
        ELSE
            RETURN pkg_dp_const.c_yes;
        END IF;
    END fn_is_positive_or_zero;


    PROCEDURE pr_standardize_fact_witness (
        p_witness_count IN OUT NUMBER,
        p_has_witness   IN OUT NUMBER,
        p_is_closed     IN OUT NUMBER,
        p_reported_date IN OUT DATE,
        p_closed_date   IN OUT DATE
    ) IS
    BEGIN
        IF p_witness_count IS NULL THEN
            p_witness_count := 0;
        END IF;

        IF fn_is_positive_or_zero(p_witness_count) = pkg_dp_const.c_no THEN
            RAISE_APPLICATION_ERROR(-20001, 'Validation error: witness_count cannot be negative');
        END IF;

        IF p_witness_count > 0 THEN
            p_has_witness := pkg_dp_const.c_yes;
        ELSE
            p_has_witness := pkg_dp_const.c_no;
        END IF;

        IF p_closed_date IS NOT NULL THEN
            p_is_closed := pkg_dp_const.c_yes;
        END IF;

        IF p_reported_date IS NULL THEN
            p_reported_date := SYSDATE;
        END IF;

        IF p_is_closed = pkg_dp_const.c_yes AND p_closed_date IS NULL THEN
            p_closed_date := p_reported_date;
        END IF;
    END pr_standardize_fact_witness;

END pkg_dp_validation;
/
SHOW ERRORS;


-- ===============================
-- PACKAGE 3: AUDIT LOGGER
-- ===============================
CREATE OR REPLACE PACKAGE pkg_dp_audit AS

    PROCEDURE pr_log_fact_witness_change (
        p_action_type     IN VARCHAR2,
        p_pk_value        IN NUMBER,
        p_old_has_witness IN NUMBER,
        p_new_has_witness IN NUMBER,
        p_old_is_closed   IN NUMBER,
        p_new_is_closed   IN NUMBER,
        p_old_witness_cnt IN NUMBER,
        p_new_witness_cnt IN NUMBER
    );

END pkg_dp_audit;
/
SHOW ERRORS;


CREATE OR REPLACE PACKAGE BODY pkg_dp_audit AS

    PROCEDURE pr_log_fact_witness_change (
        p_action_type     IN VARCHAR2,
        p_pk_value        IN NUMBER,
        p_old_has_witness IN NUMBER,
        p_new_has_witness IN NUMBER,
        p_old_is_closed   IN NUMBER,
        p_new_is_closed   IN NUMBER,
        p_old_witness_cnt IN NUMBER,
        p_new_witness_cnt IN NUMBER
    ) IS
    BEGIN
        INSERT INTO dp_fact_audit_log (
            audit_id, action_type, table_name, pk_value,
            user_name,
            old_has_witness, new_has_witness,
            old_is_closed,   new_is_closed,
            old_witness_cnt, new_witness_cnt
        ) VALUES (
            seq_dp_audit.NEXTVAL,
            p_action_type,
            pkg_dp_const.c_table_fact_witness,
            p_pk_value,
            USER,
            p_old_has_witness, p_new_has_witness,
            p_old_is_closed,   p_new_is_closed,
            p_old_witness_cnt, p_new_witness_cnt
        );
    END pr_log_fact_witness_change;

END pkg_dp_audit;
/
SHOW ERRORS;

