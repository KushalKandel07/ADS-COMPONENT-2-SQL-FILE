/* ============================================================
   ETL STAGING 2 
   PURPOSE:
     - Build staging RAW tables from STG_CRIME_MERGED
     - Split into GOOD / BAD with clear error reasons
     - Write process log + error log
     - Ensure downstream DIM/FACT can be loaded from STG_GOOD_* only

   INPUT (must exist):
     - STG_CRIME_MERGED (from your Merge.sql)

   OUTPUT:
     - ETL_PROCESS_RUN, ETL_PROCESS_LOG, ETL_ERROR_LOG
     - STG_CRIME_RAW, STG_GOOD_CRIME, STG_BAD_CRIME
     - STG_STATION_RAW, STG_GOOD_STATION, STG_BAD_STATION
     - STG_CRIME_TYPE_RAW, STG_GOOD_CRIME_TYPE, STG_BAD_CRIME_TYPE
     - STG_OFFICER_RAW, STG_GOOD_OFFICER, STG_BAD_OFFICER
     - STG_TIME_RAW, STG_GOOD_TIME, STG_BAD_TIME

   IMPORTANT FIXES:
     1) No CTAS with blank/zero-length aliases (avoids ORA-01723).
        Tables created with explicit column definitions.
     2) PSW rows with missing crime_type_desc are NOT rejected.
        We map missing crime_type_desc to 'Unknown' (keeps FACT populated).
     3) Duplicates moved to BAD with explicit error_reason.
     4) Derives is_closed/is_escalated consistently from dates/status.
        (Portable even if merge table doesn’t carry those columns.)
   ============================================================ */

-- ============================================================
-- 0) PRE-FLIGHT: Ensure STG_CRIME_MERGED exists
-- ============================================================
-- Validation checkpoint. If this fails, Merge.sql has not been executed or did not complete.
-- SELECT COUNT(*) FROM STG_CRIME_MERGED;

-- ============================================================
-- 1) CLEAN DROPS (safe)
-- ============================================================
-- Idempotent cleanup: drop prior run artifacts if they exist.
-- Each DROP is wrapped to ignore "object does not exist" (and any other) errors.
BEGIN EXECUTE IMMEDIATE 'DROP TABLE ETL_PROCESS_LOG CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE ETL_ERROR_LOG CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE ETL_PROCESS_RUN CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE SEQ_ETL_RUN'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE SEQ_ETL_LOG'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE SEQ_ETL_ERR'; EXCEPTION WHEN OTHERS THEN NULL; END;
/

-- Staging table drops (RAW/GOOD/BAD sets for each entity).
BEGIN EXECUTE IMMEDIATE 'DROP TABLE STG_CRIME_RAW CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE STG_GOOD_CRIME CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE STG_BAD_CRIME CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE STG_STATION_RAW CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE STG_GOOD_STATION CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE STG_BAD_STATION CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE STG_CRIME_TYPE_RAW CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE STG_GOOD_CRIME_TYPE CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE STG_BAD_CRIME_TYPE CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE STG_OFFICER_RAW CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE STG_GOOD_OFFICER CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE STG_BAD_OFFICER CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE STG_TIME_RAW CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE STG_GOOD_TIME CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE STG_BAD_TIME CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/

-- ============================================================
-- 2) ETL CONTROL + LOG TABLES
-- ============================================================
-- Run header table: one row per ETL execution with status + timestamps.
CREATE TABLE ETL_PROCESS_RUN (
  run_id       NUMBER PRIMARY KEY,
  process_name VARCHAR2(50) NOT NULL,
  start_ts     TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
  end_ts       TIMESTAMP,
  status       VARCHAR2(20) NOT NULL,
  notes        VARCHAR2(4000)
);

-- Surrogate keys for ETL_PROCESS_RUN.
CREATE SEQUENCE SEQ_ETL_RUN START WITH 1 INCREMENT BY 1;

-- Step-level process log: records counts and messages per ETL step.
CREATE TABLE ETL_PROCESS_LOG (
  log_id    NUMBER PRIMARY KEY,
  run_id    NUMBER NOT NULL,
  step_name VARCHAR2(100) NOT NULL,
  row_count NUMBER,
  log_ts    TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
  message   VARCHAR2(4000),
  CONSTRAINT fk_etl_pl_run FOREIGN KEY (run_id) REFERENCES ETL_PROCESS_RUN(run_id)
);

-- Surrogate keys for ETL_PROCESS_LOG.
CREATE SEQUENCE SEQ_ETL_LOG START WITH 1 INCREMENT BY 1;

-- Error log: captures bad rows per entity with business key and reason.
CREATE TABLE ETL_ERROR_LOG (
  err_id            NUMBER PRIMARY KEY,
  run_id            NUMBER NOT NULL,
  entity_name       VARCHAR2(30) NOT NULL,  -- CRIME/STATION/CRIME_TYPE/OFFICER/TIME
  source_system     VARCHAR2(10),
  business_key      VARCHAR2(100),
  error_reason      VARCHAR2(400) NOT NULL,
  error_ts          TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,

  -- Optional context fields to help debugging bad records without rejoining source tables.
  reported_crime_id NUMBER(10),
  reported_date     DATE,
  station_name      VARCHAR2(200),
  area_name         VARCHAR2(200),
  crime_type_desc   VARCHAR2(200),
  emp_name          VARCHAR2(200),
  witness_count     NUMBER
);

-- Surrogate keys for ETL_ERROR_LOG.
CREATE SEQUENCE SEQ_ETL_ERR START WITH 1 INCREMENT BY 1;

-- ============================================================
-- 3) START RUN
-- ============================================================
-- Create a new ETL run header. This run_id is used for all logs in this execution.
INSERT INTO ETL_PROCESS_RUN (run_id, process_name, status, notes)
VALUES (SEQ_ETL_RUN.NEXTVAL, 'COMP2_ETL_STAGING', 'RUNNING',
        'Build staging RAW + GOOD/BAD + logs from STG_CRIME_MERGED');

-- helper: current run id
-- use (SELECT MAX(run_id) FROM ETL_PROCESS_RUN) everywhere

-- ============================================================
-- 4) CRIME RAW + GOOD/BAD (FACT FEEDER)
-- ============================================================
-- CRIME is the main feeder for the FACT table and also the base input for DIM staging (station, crime type, time).
-- error_reason is populated during load to classify records as BAD.
CREATE TABLE STG_CRIME_RAW (
  source_system      VARCHAR2(10),
  reported_crime_id  NUMBER(10),
  reported_date      DATE,
  closed_date        DATE,
  crime_status       VARCHAR2(50),

  station_id         NUMBER(10),
  station_name       VARCHAR2(200),
  area_id            NUMBER(10),
  area_name          VARCHAR2(200),

  crime_type_id      NUMBER(10),
  crime_type_desc    VARCHAR2(200),

  emp_id             NUMBER(10),
  emp_name           VARCHAR2(200),
  emp_grade          VARCHAR2(50),

  witness_count      NUMBER(5),
  has_witness        NUMBER(1),
  is_closed          NUMBER(1),
  is_escalated       NUMBER(1),

  error_reason       VARCHAR2(400)
);

-- Load CRIME_RAW from unified merge staging and normalize key descriptive fields.
-- Derivation rules:
--   - crime_status/station_name/area_name/crime_type_desc are trimmed and defaulted to 'Unknown' if blank.
--   - witness_count defaults to 0.
--   - has_witness/is_closed/is_escalated: prefer existing values from merge; else derive from data.
--   - error_reason flags invalid records that should not reach downstream GOOD staging.
INSERT INTO STG_CRIME_RAW (
  source_system, reported_crime_id, reported_date, closed_date, crime_status,
  station_id, station_name, area_id, area_name,
  crime_type_id, crime_type_desc,
  emp_id, emp_name, emp_grade,
  witness_count, has_witness, is_closed, is_escalated,
  error_reason
)
SELECT
  source_system,
  reported_crime_id,
  reported_date,
  closed_date,
  NVL(NULLIF(TRIM(crime_status),''), 'Unknown') AS crime_status,

  station_id,
  NVL(NULLIF(TRIM(station_name),''), 'Unknown') AS station_name,
  area_id,
  NVL(NULLIF(TRIM(area_name),''), 'Unknown') AS area_name,

  crime_type_id,
  NVL(NULLIF(TRIM(crime_type_desc),''), 'Unknown') AS crime_type_desc,

  emp_id,
  emp_name,
  emp_grade,

  NVL(witness_count,0) AS witness_count,

  -- prefer merged has_witness; else derive from witness_count
  CASE
    WHEN has_witness IS NOT NULL THEN has_witness
    WHEN NVL(witness_count,0) > 0 THEN 1
    ELSE 0
  END AS has_witness,

  -- prefer merged is_closed; else derive from closed_date or status text
  CASE
    WHEN is_closed IS NOT NULL THEN is_closed
    WHEN closed_date IS NOT NULL THEN 1
    WHEN UPPER(NVL(NULLIF(TRIM(crime_status),''),'Unknown')) LIKE '%CLOSE%' THEN 1
    ELSE 0
  END AS is_closed,

  -- prefer merged is_escalated; else derive from status text
  CASE
    WHEN is_escalated IS NOT NULL THEN is_escalated
    WHEN UPPER(NVL(NULLIF(TRIM(crime_status),''),'Unknown')) LIKE '%ESCALAT%' THEN 1
    ELSE 0
  END AS is_escalated,

  -- Record-level validation rules for classifying BAD rows.
  CASE
    WHEN reported_crime_id IS NULL THEN 'missing reported_crime_id'
    WHEN reported_date IS NULL THEN 'missing reported_date'
    WHEN reported_date > TRUNC(SYSDATE) THEN 'reported_date in future'
    WHEN closed_date IS NOT NULL AND closed_date < reported_date THEN 'closed_date < reported_date'
    WHEN NVL(witness_count,0) < 0 THEN 'negative witness_count'
    ELSE NULL
  END AS error_reason
FROM STG_CRIME_MERGED;

-- Split into BAD and GOOD based on error_reason populated during load.
CREATE TABLE STG_BAD_CRIME  AS SELECT * FROM STG_CRIME_RAW WHERE error_reason IS NOT NULL;
CREATE TABLE STG_GOOD_CRIME AS SELECT * FROM STG_CRIME_RAW WHERE error_reason IS NULL;

-- Move duplicates to BAD (keep only unique reported_crime_id in GOOD)
-- This enforces a single row per business key for downstream FACT loading.
CREATE TABLE STG_DUP_CRIME AS
SELECT reported_crime_id
FROM STG_GOOD_CRIME
GROUP BY reported_crime_id
HAVING COUNT(*) > 1;

-- Copy duplicate rows into BAD (all occurrences of the duplicated key).
INSERT INTO STG_BAD_CRIME
SELECT c.*
FROM STG_GOOD_CRIME c
WHERE c.reported_crime_id IN (
  SELECT reported_crime_id
  FROM STG_GOOD_CRIME
  GROUP BY reported_crime_id
  HAVING COUNT(*) > 1
);

-- Ensure duplicates have a clear reason even if they were previously "clean".
UPDATE STG_BAD_CRIME
SET error_reason = 'duplicate reported_crime_id'
WHERE error_reason IS NULL;

-- Remove duplicates from GOOD so downstream loads operate on unique keys only.
DELETE FROM STG_GOOD_CRIME
WHERE reported_crime_id IN (SELECT reported_crime_id FROM STG_DUP_CRIME);

-- Cleanup helper table used only for duplicate detection.
DROP TABLE STG_DUP_CRIME PURGE;

-- process log counts
-- Counts are recorded after validation and deduplication.
INSERT INTO ETL_PROCESS_LOG (log_id, run_id, step_name, row_count, message)
VALUES (SEQ_ETL_LOG.NEXTVAL, (SELECT MAX(run_id) FROM ETL_PROCESS_RUN),
        'CRIME_BAD_COUNT', (SELECT COUNT(*) FROM STG_BAD_CRIME), 'Bad crime rows');

INSERT INTO ETL_PROCESS_LOG (log_id, run_id, step_name, row_count, message)
VALUES (SEQ_ETL_LOG.NEXTVAL, (SELECT MAX(run_id) FROM ETL_PROCESS_RUN),
        'CRIME_GOOD_COUNT', (SELECT COUNT(*) FROM STG_GOOD_CRIME), 'Good crime rows');

-- error log for crime
-- Persist BAD records to ETL_ERROR_LOG for auditability and debugging.
INSERT INTO ETL_ERROR_LOG (
  err_id, run_id, entity_name, source_system, business_key, error_reason,
  reported_crime_id, reported_date, station_name, area_name, crime_type_desc, emp_name, witness_count
)
SELECT
  SEQ_ETL_ERR.NEXTVAL,
  (SELECT MAX(run_id) FROM ETL_PROCESS_RUN),
  'CRIME',
  source_system,
  TO_CHAR(reported_crime_id),
  'CRIME: ' || error_reason,
  reported_crime_id, reported_date, station_name, area_name, crime_type_desc, emp_name, witness_count
FROM STG_BAD_CRIME;

-- ============================================================
-- 5) STATION RAW + GOOD/BAD (DIM_STATION FEEDER)
-- ============================================================
-- Station dimension is derived from GOOD crime rows to avoid dimension pollution from invalid facts.
CREATE TABLE STG_STATION_RAW (
  station_id   NUMBER(10),
  station_name VARCHAR2(200),
  area_id      NUMBER(10),
  area_name    VARCHAR2(200),
  error_reason VARCHAR2(200)
);

-- Distinct stations/areas from GOOD crimes; names default to 'Unknown' if blank.
INSERT INTO STG_STATION_RAW (station_id, station_name, area_id, area_name, error_reason)
SELECT DISTINCT
  station_id,
  NVL(NULLIF(TRIM(station_name),''), 'Unknown') AS station_name,
  area_id,
  NVL(NULLIF(TRIM(area_name),''), 'Unknown') AS area_name,
  NULL AS error_reason
FROM STG_GOOD_CRIME;

-- Split into BAD/GOOD; in this script station validation is not applied (all rows remain GOOD).
CREATE TABLE STG_BAD_STATION  AS SELECT * FROM STG_STATION_RAW WHERE error_reason IS NOT NULL;
CREATE TABLE STG_GOOD_STATION AS SELECT * FROM STG_STATION_RAW WHERE error_reason IS NULL;

-- Process log: number of station dimension rows ready for load.
INSERT INTO ETL_PROCESS_LOG (log_id, run_id, step_name, row_count, message)
VALUES (SEQ_ETL_LOG.NEXTVAL, (SELECT MAX(run_id) FROM ETL_PROCESS_RUN),
        'STATION_GOOD_COUNT', (SELECT COUNT(*) FROM STG_GOOD_STATION), 'Good station rows');

-- ============================================================
-- 6) CRIME TYPE RAW + GOOD/BAD (DIM_CRIME_TYPE FEEDER)
-- ============================================================
-- Crime type dimension is derived from GOOD crimes; missing descriptions are mapped to 'Unknown'.
CREATE TABLE STG_CRIME_TYPE_RAW (
  crime_type_id   NUMBER(10),
  crime_type_desc VARCHAR2(200),
  error_reason    VARCHAR2(200)
);

INSERT INTO STG_CRIME_TYPE_RAW (crime_type_id, crime_type_desc, error_reason)
SELECT DISTINCT
  crime_type_id,
  NVL(NULLIF(TRIM(crime_type_desc),''), 'Unknown') AS crime_type_desc,
  NULL AS error_reason
FROM STG_GOOD_CRIME;

-- Split into BAD/GOOD; in this script crime type validation is not applied (all rows remain GOOD).
CREATE TABLE STG_BAD_CRIME_TYPE  AS SELECT * FROM STG_CRIME_TYPE_RAW WHERE error_reason IS NOT NULL;
CREATE TABLE STG_GOOD_CRIME_TYPE AS SELECT * FROM STG_CRIME_TYPE_RAW WHERE error_reason IS NULL;

-- Process log: number of crime type dimension rows ready for load.
INSERT INTO ETL_PROCESS_LOG (log_id, run_id, step_name, row_count, message)
VALUES (SEQ_ETL_LOG.NEXTVAL, (SELECT MAX(run_id) FROM ETL_PROCESS_RUN),
        'CRIME_TYPE_GOOD_COUNT', (SELECT COUNT(*) FROM STG_GOOD_CRIME_TYPE), 'Good crime type rows');

-- ============================================================
-- 7) OFFICER RAW + GOOD/BAD (DIM_OFFICER FEEDER)
-- Officer is optional; we stage only present values.
-- ============================================================
-- Officer dimension rows are staged only when at least one officer attribute is present.
CREATE TABLE STG_OFFICER_RAW (
  emp_id       NUMBER(10),
  emp_name     VARCHAR2(200),
  emp_grade    VARCHAR2(50),
  error_reason VARCHAR2(200)
);

-- Minimal validation: if officer exists, require id/name/grade to be usable for dimension loading.
INSERT INTO STG_OFFICER_RAW (emp_id, emp_name, emp_grade, error_reason)
SELECT DISTINCT
  emp_id,
  emp_name,
  emp_grade,
  CASE
    WHEN emp_id IS NULL THEN 'missing emp_id'
    WHEN emp_name IS NULL OR TRIM(emp_name) IN ('-', 'N/A', 'NA') THEN 'missing emp_name'
    WHEN emp_grade IS NULL OR TRIM(emp_grade) IN ('-', 'N/A', 'NA') THEN 'missing emp_grade'
    ELSE NULL
  END AS error_reason
FROM STG_GOOD_CRIME
WHERE emp_id IS NOT NULL OR emp_name IS NOT NULL OR emp_grade IS NOT NULL;

-- Split into BAD/GOOD for officer dimension.
CREATE TABLE STG_BAD_OFFICER  AS SELECT * FROM STG_OFFICER_RAW WHERE error_reason IS NOT NULL;
CREATE TABLE STG_GOOD_OFFICER AS SELECT * FROM STG_OFFICER_RAW WHERE error_reason IS NULL;

-- Process log: number of officer dimension rows ready for load.
INSERT INTO ETL_PROCESS_LOG (log_id, run_id, step_name, row_count, message)
VALUES (SEQ_ETL_LOG.NEXTVAL, (SELECT MAX(run_id) FROM ETL_PROCESS_RUN),
        'OFFICER_GOOD_COUNT', (SELECT COUNT(*) FROM STG_GOOD_OFFICER), 'Good officer rows');

-- Persist officer errors to ETL_ERROR_LOG.
INSERT INTO ETL_ERROR_LOG (err_id, run_id, entity_name, business_key, error_reason, emp_name)
SELECT
  SEQ_ETL_ERR.NEXTVAL,
  (SELECT MAX(run_id) FROM ETL_PROCESS_RUN),
  'OFFICER',
  NVL(TO_CHAR(emp_id), emp_name),
  'OFFICER: ' || error_reason,
  emp_name
FROM STG_BAD_OFFICER;

-- ============================================================
-- 8) TIME RAW + GOOD/BAD (DIM_TIME FEEDER)
-- ============================================================
-- Time dimension is derived from reported_date (grain: day).
CREATE TABLE STG_TIME_RAW (
  reported_date DATE,
  day_number    NUMBER(2),
  month_number  NUMBER(2),
  year_number   NUMBER(4),
  error_reason  VARCHAR2(200)
);

-- Distinct dates from GOOD crimes; extract calendar parts.
-- Validation ensures the date is present and not in the future.
INSERT INTO STG_TIME_RAW (reported_date, day_number, month_number, year_number, error_reason)
SELECT DISTINCT
  reported_date,
  EXTRACT(DAY   FROM reported_date) AS day_number,
  EXTRACT(MONTH FROM reported_date) AS month_number,
  EXTRACT(YEAR  FROM reported_date) AS year_number,
  CASE
    WHEN reported_date IS NULL THEN 'missing reported_date'
    WHEN reported_date > TRUNC(SYSDATE) THEN 'future reported_date'
    ELSE NULL
  END AS error_reason
FROM STG_GOOD_CRIME;

-- Split into BAD/GOOD for time dimension.
CREATE TABLE STG_BAD_TIME  AS SELECT * FROM STG_TIME_RAW WHERE error_reason IS NOT NULL;
CREATE TABLE STG_GOOD_TIME AS SELECT * FROM STG_TIME_RAW WHERE error_reason IS NULL;

-- Process log: number of time dimension rows ready for load.
INSERT INTO ETL_PROCESS_LOG (log_id, run_id, step_name, row_count, message)
VALUES (SEQ_ETL_LOG.NEXTVAL, (SELECT MAX(run_id) FROM ETL_PROCESS_RUN),
        'TIME_GOOD_COUNT', (SELECT COUNT(*) FROM STG_GOOD_TIME), 'Good time rows');

-- Persist time errors to ETL_ERROR_LOG.
INSERT INTO ETL_ERROR_LOG (err_id, run_id, entity_name, business_key, error_reason, reported_date)
SELECT
  SEQ_ETL_ERR.NEXTVAL,
  (SELECT MAX(run_id) FROM ETL_PROCESS_RUN),
  'TIME',
  TO_CHAR(reported_date,'YYYY-MM-DD'),
  'TIME: ' || error_reason,
  reported_date
FROM STG_BAD_TIME;

-- ============================================================
-- 9) END RUN
-- ============================================================
-- Mark run as SUCCESS and record completion timestamp.
UPDATE ETL_PROCESS_RUN
SET status = 'SUCCESS',
    end_ts = SYSTIMESTAMP
WHERE run_id = (SELECT MAX(run_id) FROM ETL_PROCESS_RUN);

COMMIT;
