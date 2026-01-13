-- =====================================================
-- STEP 3: TRIGGERS (Validation + Audit)
-- Run after: 01_dp_foundation_objects.sql, 02_dp_core_packages.sql
-- ===============================
-- TRIGGER 1: Validation + Standardization
-- Calls pkg_dp_validation to enforce rules consistently
-- ===============================
CREATE OR REPLACE TRIGGER trg_fact_crime_witness_validate
BEFORE INSERT OR UPDATE ON fact_crime_witness
FOR EACH ROW
BEGIN
    pkg_dp_validation.pr_standardize_fact_witness(
        p_witness_count => :NEW.witness_count,
        p_has_witness   => :NEW.has_witness,
        p_is_closed     => :NEW.is_closed,
        p_reported_date => :NEW.reported_date,
        p_closed_date   => :NEW.closed_date
    );
END;
/
SHOW ERRORS;


-- ===============================
-- TRIGGER 2: Audit logging
-- Calls pkg_dp_audit to write into dp_fact_audit_log
-- ===============================
CREATE OR REPLACE TRIGGER trg_fact_crime_witness_audit
AFTER INSERT OR UPDATE OR DELETE ON fact_crime_witness
FOR EACH ROW
BEGIN
    IF INSERTING THEN
        pkg_dp_audit.pr_log_fact_witness_change(
            p_action_type     => pkg_dp_const.c_action_insert,
            p_pk_value        => :NEW.fact_crime_key,
            p_old_has_witness => NULL,
            p_new_has_witness => :NEW.has_witness,
            p_old_is_closed   => NULL,
            p_new_is_closed   => :NEW.is_closed,
            p_old_witness_cnt => NULL,
            p_new_witness_cnt => :NEW.witness_count
        );
    ELSIF UPDATING THEN
        pkg_dp_audit.pr_log_fact_witness_change(
            p_action_type     => pkg_dp_const.c_action_update,
            p_pk_value        => :NEW.fact_crime_key,
            p_old_has_witness => :OLD.has_witness,
            p_new_has_witness => :NEW.has_witness,
            p_old_is_closed   => :OLD.is_closed,
            p_new_is_closed   => :NEW.is_closed,
            p_old_witness_cnt => :OLD.witness_count,
            p_new_witness_cnt => :NEW.witness_count
        );
    ELSIF DELETING THEN
        pkg_dp_audit.pr_log_fact_witness_change(
            p_action_type     => pkg_dp_const.c_action_delete,
            p_pk_value        => :OLD.fact_crime_key,
            p_old_has_witness => :OLD.has_witness,
            p_new_has_witness => NULL,
            p_old_is_closed   => :OLD.is_closed,
            p_new_is_closed   => NULL,
            p_old_witness_cnt => :OLD.witness_count,
            p_new_witness_cnt => NULL
        );
    END IF;
END;
/
SHOW ERRORS;


-- ===============================
-- VERIFICATION 
-- ===============================
SELECT object_name, object_type, status
FROM user_objects
WHERE object_name IN (
    'TRG_FACT_CRIME_WITNESS_VALIDATE',
    'TRG_FACT_CRIME_WITNESS_AUDIT'
)
ORDER BY object_name, object_type;