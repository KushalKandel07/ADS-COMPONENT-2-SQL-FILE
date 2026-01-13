-- STEP 1: DATA PRODUCT TABLES + SEQUENCES
-- ==================================================

-- Drop tables (use CASCADE CONSTRAINTS to avoid FK issues)
DROP TABLE dp_crime_kpi_summary CASCADE CONSTRAINTS;
DROP TABLE dp_fact_audit_log CASCADE CONSTRAINTS;
DROP TABLE dp_refresh_log CASCADE CONSTRAINTS;

-- Drop sequences
DROP SEQUENCE seq_dp_audit;
DROP SEQUENCE seq_dp_refresh;


-- 1A) Audit table
CREATE TABLE dp_fact_audit_log (
    audit_id        NUMBER PRIMARY KEY,
    audit_ts        TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    action_type     VARCHAR2(10) NOT NULL,
    table_name      VARCHAR2(30) NOT NULL,
    pk_value        NUMBER,
    user_name       VARCHAR2(128) DEFAULT USER NOT NULL,
    old_has_witness NUMBER(1),
    new_has_witness NUMBER(1),
    old_is_closed   NUMBER(1),
    new_is_closed   NUMBER(1),
    old_witness_cnt NUMBER(5),
    new_witness_cnt NUMBER(5)
);

-- 1B) KPI summary table
CREATE TABLE dp_crime_kpi_summary (
    year_num        NUMBER(4) NOT NULL,
    month_num       NUMBER(2) NOT NULL,
    station_key     NUMBER NOT NULL,
    crime_type_key  NUMBER NOT NULL,
    total_crimes    NUMBER NOT NULL,
    witness_crimes  NUMBER NOT NULL,
    closed_crimes   NUMBER NOT NULL,
    witness_closed  NUMBER NOT NULL,
    witness_effectiveness_pct NUMBER(6,2) NOT NULL,
    last_refresh_ts TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT pk_dp_crime_kpi_summary PRIMARY KEY (year_num, month_num, station_key, crime_type_key)
);

-- 1C) Refresh run log
CREATE TABLE dp_refresh_log (
    refresh_id      NUMBER PRIMARY KEY,
    refresh_ts      TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    refresh_year    NUMBER(4),
    refresh_month   NUMBER(2),
    rows_merged     NUMBER,
    status          VARCHAR2(20),
    message         VARCHAR2(4000)
);

-- 1D) Sequences
CREATE SEQUENCE seq_dp_audit START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_dp_refresh START WITH 1 INCREMENT BY 1 NOCACHE;

-- 1E) Verification queries 
SELECT table_name
FROM user_tables
WHERE table_name IN ('DP_FACT_AUDIT_LOG','DP_CRIME_KPI_SUMMARY','DP_REFRESH_LOG')
ORDER BY table_name;

SELECT sequence_name
FROM user_sequences
WHERE sequence_name IN ('SEQ_DP_AUDIT','SEQ_DP_REFRESH')
ORDER BY sequence_name;
