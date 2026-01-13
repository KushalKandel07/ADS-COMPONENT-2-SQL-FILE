/* ============================================================
TRANSFORMATION + LOADING (
   PURPOSE:
     Load Data Mart (star schema) tables using STG_GOOD_* only:
       - Dim_Time
       - Dim_Station
       - Dim_Crime_Type
       - Dim_Officer
       - Fact_Crime_Witness

   INPUT (must exist):
     - STG_GOOD_CRIME
     - STG_GOOD_TIME
     - STG_GOOD_STATION
     - STG_GOOD_CRIME_TYPE
     - STG_GOOD_OFFICER

   OUTPUT:
     - Dim_Time, Dim_Station, Dim_Crime_Type, Dim_Officer
     - Fact_Crime_Witness

   DESIGN NOTES:
     - Script is re-runnable: drops mart tables and sequences safely.
     - Dimensions are populated before the fact table.
     - Fact uses LEFT JOINs to avoid dropping rows when a dimension lookup fails.
     - reported_crime_id is enforced unique in the fact to prevent duplicates.
   ============================================================ */

-- ============================================================
-- 0) PRE-CHECKS (optional but recommended)
-- ============================================================
-- Sanity checks to confirm staging is populated before loading the mart.
-- SELECT COUNT(*) FROM STG_GOOD_CRIME;
-- SELECT COUNT(*) FROM STG_GOOD_TIME;
-- SELECT COUNT(*) FROM STG_GOOD_STATION;
-- SELECT COUNT(*) FROM STG_GOOD_CRIME_TYPE;
-- SELECT COUNT(*) FROM STG_GOOD_OFFICER;

-- ============================================================
-- 1) DROP MART TABLES (safe re-run)
-- ============================================================
-- Drop fact first (it depends on dimensions), then drop dimensions.
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE Fact_Crime_Witness CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE Dim_Officer CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE Dim_Crime_Type CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE Dim_Station CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE Dim_Time CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL; END;
/

-- Drop sequences if they exist (supports clean re-runs).
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE seq_dim_time'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE seq_dim_station'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE seq_dim_crime_type'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE seq_dim_officer'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE seq_fact_crime'; EXCEPTION WHEN OTHERS THEN NULL; END;
/

-- ============================================================
-- 2) CREATE DIMENSIONS + FACT (DDL)
-- ============================================================
-- DDL establishes the star schema structure and referential integrity.

-- DIM TIME
-- Stores calendar attributes for reported_date at day grain.
CREATE TABLE Dim_Time (
  time_key      NUMBER PRIMARY KEY,
  day_number    NUMBER(2),
  month_number  NUMBER(2),
  year_number   NUMBER(4)
);
CREATE SEQUENCE seq_dim_time START WITH 1;

-- DIM STATION
-- Stores station and area attributes (station_id may be null for some sources).
CREATE TABLE Dim_Station (
  station_key   NUMBER PRIMARY KEY,
  station_id    NUMBER(10),
  station_name  VARCHAR2(200),
  area_id       NUMBER(10),
  area_name     VARCHAR2(200)
);
CREATE SEQUENCE seq_dim_station START WITH 1;

-- DIM CRIME TYPE
-- Stores standardized crime type identifiers/descriptions.
CREATE TABLE Dim_Crime_Type (
  crime_type_key  NUMBER PRIMARY KEY,
  crime_type_id   NUMBER(10),
  crime_type_desc VARCHAR2(200)
);
CREATE SEQUENCE seq_dim_crime_type START WITH 1;

-- DIM OFFICER
-- Stores officer attributes; script also inserts an "Unknown" officer row later.
CREATE TABLE Dim_Officer (
  officer_key  NUMBER PRIMARY KEY,
  emp_id       NUMBER(10),
  emp_name     VARCHAR2(200),
  emp_grade    VARCHAR2(50)
);
CREATE SEQUENCE seq_dim_officer START WITH 1;

-- FACT
-- Central fact table for crime + witness measures, with FKs to all dimensions.
CREATE TABLE Fact_Crime_Witness (
  fact_crime_key    NUMBER PRIMARY KEY,
  time_key          NUMBER NOT NULL,
  station_key       NUMBER NOT NULL,
  crime_type_key    NUMBER NOT NULL,
  officer_key       NUMBER,
  reported_crime_id NUMBER(10) NOT NULL,
  witness_count     NUMBER(5) DEFAULT 0 NOT NULL,
  has_witness       NUMBER(1) DEFAULT 0 NOT NULL,
  is_escalated      NUMBER(1) DEFAULT 0 NOT NULL,
  is_closed         NUMBER(1) DEFAULT 0 NOT NULL,
  reported_date     DATE,
  closed_date       DATE,
  CONSTRAINT fk_fact_time FOREIGN KEY (time_key) REFERENCES Dim_Time(time_key),
  CONSTRAINT fk_fact_station FOREIGN KEY (station_key) REFERENCES Dim_Station(station_key),
  CONSTRAINT fk_fact_crime_type FOREIGN KEY (crime_type_key) REFERENCES Dim_Crime_Type(crime_type_key),
  CONSTRAINT fk_fact_officer FOREIGN KEY (officer_key) REFERENCES Dim_Officer(officer_key)
);
CREATE SEQUENCE seq_fact_crime START WITH 1;

-- Ensure one fact row per reported_crime_id.
ALTER TABLE Fact_Crime_Witness
ADD CONSTRAINT uq_fact_reported_crime UNIQUE (reported_crime_id);

COMMIT;

-- ============================================================
-- 4) TRANSFORMATION + LOADING: DIMENSIONS (from STG_GOOD_* only)
-- ============================================================
-- Load order: Time -> Station -> Crime Type -> Officer.
-- Dimensions are built from staging so Fact loads can resolve surrogate keys.

-- 4A) Dim_Time
-- Loads distinct day/month/year from STG_GOOD_TIME, avoiding duplicates in Dim_Time.
INSERT INTO Dim_Time (time_key, day_number, month_number, year_number)
SELECT seq_dim_time.NEXTVAL, t.day_number, t.month_number, t.year_number
FROM (
  SELECT DISTINCT day_number, month_number, year_number
  FROM STG_GOOD_TIME
) t
WHERE NOT EXISTS (
  SELECT 1 FROM Dim_Time dt
  WHERE dt.day_number = t.day_number
    AND dt.month_number = t.month_number
    AND dt.year_number = t.year_number
);

-- 4B) Dim_Station
-- Inserts stations that have a station_id (typically PRCS).
INSERT INTO Dim_Station (station_key, station_id, station_name, area_id, area_name)
SELECT seq_dim_station.NEXTVAL,
       station_id,
       station_name,
       area_id,
       area_name
FROM (
  SELECT DISTINCT station_id, station_name, area_id, area_name
  FROM STG_GOOD_STATION
  WHERE station_id IS NOT NULL
);

-- Insert PSW stations (they do NOT have station_id → generate one)
-- For rows where station_id is missing, assign a generated negative-ish range via (1000 - ROW_NUMBER()).
INSERT INTO Dim_Station (station_key, station_id, station_name, area_id, area_name)
SELECT seq_dim_station.NEXTVAL,
       (1000 - ROW_NUMBER() OVER (ORDER BY station_name)) AS station_id,
       station_name,
       area_id,
       area_name
FROM (
  SELECT DISTINCT station_name, area_id, area_name
  FROM STG_GOOD_STATION
  WHERE station_id IS NULL
    AND station_name IS NOT NULL
);

-- 4C) Dim_Crime_Type
-- Inserts distinct crime types. Maps NULL crime_type_id to -1 and NULL/blank description to 'Unknown'.
-- Uses NOT EXISTS to avoid loading duplicates if the script is re-run without dropping.
INSERT INTO Dim_Crime_Type (crime_type_key, crime_type_id, crime_type_desc)
SELECT seq_dim_crime_type.NEXTVAL,
       NVL(c.crime_type_id, -1),
       NVL(c.crime_type_desc, 'Unknown')
FROM (
  SELECT DISTINCT crime_type_id, crime_type_desc
  FROM STG_GOOD_CRIME_TYPE
) c
WHERE NOT EXISTS (
  SELECT 1 FROM Dim_Crime_Type dct
  WHERE dct.crime_type_id = NVL(c.crime_type_id,-1)
    AND dct.crime_type_desc = NVL(c.crime_type_desc,'Unknown')
);

-- 4D) Dim_Officer
-- Loads distinct officers from STG_GOOD_OFFICER with "Unknown" defaults for NULL attributes.
INSERT INTO Dim_Officer (officer_key, emp_id, emp_name, emp_grade)
SELECT seq_dim_officer.NEXTVAL,
       NVL(o.emp_id, -1),
       NVL(o.emp_name, 'Unknown'),
       NVL(o.emp_grade, 'Unknown')
FROM (
  SELECT DISTINCT emp_id, emp_name, emp_grade
  FROM STG_GOOD_OFFICER
) o
WHERE NOT EXISTS (
  SELECT 1 FROM Dim_Officer dof
  WHERE dof.emp_id = NVL(o.emp_id,-1)
    AND dof.emp_name = NVL(o.emp_name,'Unknown')
    AND dof.emp_grade = NVL(o.emp_grade,'Unknown')
);

-- Ensure a single "Unknown" officer row exists with officer_key = 0 for fact fallback.
INSERT INTO Dim_Officer (officer_key, emp_id, emp_name, emp_grade)
SELECT 0, -1, 'Unknown', 'Unknown'
FROM dual
WHERE NOT EXISTS (SELECT 1 FROM Dim_Officer WHERE officer_key = 0);

COMMIT;

COMMIT;

-- ============================================================
-- 5) TRANSFORMATION + LOADING: FACT (from STG_GOOD_CRIME only)
-- ============================================================
-- Fact load:
--   - Uses LEFT JOINs to avoid losing crime rows when dimension lookup fails.
--   - Uses NVL to force a fallback key of 0 when a join does not resolve.
--   - Prevents duplicate fact rows via NOT EXISTS on reported_crime_id.
-- Note: this assumes key 0 rows exist in all dimensions used with NVL(...,0).

INSERT INTO Fact_Crime_Witness (
  fact_crime_key,
  time_key,
  station_key,
  crime_type_key,
  officer_key,
  reported_crime_id,
  witness_count,
  has_witness,
  is_escalated,
  is_closed,
  reported_date,
  closed_date
)
SELECT
  seq_fact_crime.NEXTVAL,

  /* Time key (fallback to 0 = Unknown) */
  NVL(dt.time_key, 0) AS time_key,

  /* Station key (fallback to 0 = Unknown) */
  NVL(ds.station_key, 0) AS station_key,

  /* Crime type key (fallback to 0 = Unknown) */
  NVL(dct.crime_type_key, 0) AS crime_type_key,

  /* Officer key (fallback to 0 = Unknown) */
  NVL(dof.officer_key, 0) AS officer_key,

  gc.reported_crime_id,
  NVL(gc.witness_count, 0) AS witness_count,
  NVL(gc.has_witness, 0) AS has_witness,
  NVL(gc.is_escalated, 0) AS is_escalated,
  NVL(gc.is_closed, 0) AS is_closed,
  gc.reported_date,
  gc.closed_date
FROM STG_GOOD_CRIME gc

/* Use LEFT JOINs so we never drop fact rows */
LEFT JOIN Dim_Time dt
  ON dt.day_number   = EXTRACT(DAY   FROM gc.reported_date)
 AND dt.month_number = EXTRACT(MONTH FROM gc.reported_date)
 AND dt.year_number  = EXTRACT(YEAR  FROM gc.reported_date)

LEFT JOIN Dim_Station ds
  ON ds.station_name = NVL(gc.station_name, 'Unknown')
 AND ds.area_name    = NVL(gc.area_name,    'Unknown')

LEFT JOIN Dim_Crime_Type dct
  ON dct.crime_type_desc = NVL(gc.crime_type_desc, 'Unknown')

LEFT JOIN Dim_Officer dof
  ON dof.emp_id = NVL(gc.emp_id, -1)

WHERE NOT EXISTS (
  SELECT 1
  FROM Fact_Crime_Witness f
  WHERE f.reported_crime_id = gc.reported_crime_id
);

COMMIT;

-- ============================================================
-- 6) POST-LOAD VERIFICATION QUERIES (prints counts + KPI sanity)
-- ============================================================
-- These queries validate load volume and basic integrity assumptions.

-- Dimension counts
SELECT COUNT(*) dim_time FROM Dim_Time;
SELECT COUNT(*) dim_station FROM Dim_Station;
SELECT COUNT(*) dim_crime_type FROM Dim_Crime_Type;
SELECT COUNT(*) dim_officer FROM Dim_Officer;

-- Fact count
SELECT COUNT(*) fact_rows FROM Fact_Crime_Witness;

-- FK null checks (should all be 0)
SELECT
  SUM(CASE WHEN time_key IS NULL THEN 1 ELSE 0 END) null_time,
  SUM(CASE WHEN station_key IS NULL THEN 1 ELSE 0 END) null_station,
  SUM(CASE WHEN crime_type_key IS NULL THEN 1 ELSE 0 END) null_crime_type,
  SUM(CASE WHEN officer_key IS NULL THEN 1 ELSE 0 END) null_officer
FROM Fact_Crime_Witness;

-- KPI sanity
SELECT
  SUM(has_witness) has_witness,
  SUM(CASE WHEN has_witness=0 THEN 1 ELSE 0 END) no_witness,
  SUM(is_closed) closed,
  SUM(CASE WHEN is_closed=0 THEN 1 ELSE 0 END) open,
  SUM(is_escalated) escalated
FROM Fact_Crime_Witness;
