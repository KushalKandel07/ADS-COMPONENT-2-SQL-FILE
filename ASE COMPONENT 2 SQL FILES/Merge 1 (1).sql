/*==============================================================================
  Script: Merge 1 (1).sql
  Purpose:
    Create and load a unified staging table (STG_CRIME_MERGED) that standardizes
    crime data coming from two different source systems:
      - PRCS (PL_* tables)
      - PSW  (CRIME_REGISTER / LOCATION / REGION / OFFICER)

  Output Table:
    STG_CRIME_MERGED

  Key Design Notes:
    1) source_system identifies the originating system ('PRCS' or 'PSW').
    2) source_record_id stores the original source primary key (PRCS: reported_crime_id,
       PSW: crime_id) for traceability back to the source.
    3) reported_crime_id is the unified numeric key used downstream (e.g., Fact table).
       - PRCS uses the natural reported_crime_id as-is.
       - PSW is offset by +1,000,000 to avoid key collisions with PRCS.
    4) Witness metrics:
       - PRCS witness_count is derived from PL_STATEMENT (distinct witnesses per crime).
       - PSW has no witness source in this script; witness_count/has_witness default to 0.
    5) Status flags:
       - is_closed is derived from closed_date OR crime_status containing 'CLOSE'.
       - is_escalated is derived from crime_status containing 'ESCALAT'.

  Execution Notes:
    - DROP TABLE will remove the staging table if it already exists.
    - Two INSERT statements load PRCS first, then PSW.
==============================================================================*/

-- Drop and recreate staging table to ensure a clean rebuild each run.
DROP TABLE STG_CRIME_MERGED CASCADE CONSTRAINTS;

-- Unified staging structure for downstream reporting/warehouse loading.
CREATE TABLE STG_CRIME_MERGED (
  source_system      VARCHAR2(10) NOT NULL,     -- 'PRCS' or 'PSW'
  source_record_id   NUMBER(10)   NOT NULL,     -- PRCS reported_crime_id or PSW crime_id

  reported_crime_id  NUMBER(10)   NOT NULL,     -- unified numeric key used later in Fact_Crime_Witness

  reported_date      DATE ,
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

  witness_count      NUMBER(5) DEFAULT 0 NOT NULL,
  has_witness        NUMBER(1) DEFAULT 0 NOT NULL,
  is_closed          NUMBER(1) DEFAULT 0 NOT NULL,
  is_escalated       NUMBER(1) DEFAULT 0 NOT NULL,

  -- Composite PK prevents duplicates within a source system using the unified key.
  CONSTRAINT pk_stg_crime_merged PRIMARY KEY (source_system, reported_crime_id)
);


------------------------------------------------------------------------
-- Load PRCS data (PL_* tables) into unified staging.
-- - Uses PL_REPORTED_CRIME as the base.
-- - Adds station/area, crime type, lead officer, and witness metrics.
------------------------------------------------------------------------

INSERT INTO STG_CRIME_MERGED (
  source_system, source_record_id, reported_crime_id,
  reported_date, closed_date, crime_status,
  station_id, station_name, area_id, area_name,
  crime_type_id, crime_type_desc,
  emp_id, emp_name, emp_grade,
  witness_count, has_witness, is_closed, is_escalated
)
SELECT
  'PRCS' AS source_system,
  rc.reported_crime_id AS source_record_id,
  rc.reported_crime_id AS reported_crime_id,

  rc.date_reported AS reported_date,
  CASE
    -- Convert date_closed when present (stored as text in MM/DD/YYYY).
    WHEN rc.date_closed IS NOT NULL THEN TO_DATE(TRIM(rc.date_closed),'MM/DD/YYYY')
    ELSE NULL
  END AS closed_date,
  rc.crime_status,

  st.station_id,
  st.station_name,
  ar.area_id,
  ar.area_name,

  ct.crime_type_id,
  ct.crime_type_desc,

  pe.emp_id,
  pe.emp_name,
  pe.emp_grade,

  NVL(ws.witness_cnt, 0) AS witness_count,
  CASE WHEN NVL(ws.witness_cnt, 0) > 0 THEN 1 ELSE 0 END AS has_witness,
  CASE
    -- Closed if explicit close date exists OR status text implies closed.
    WHEN rc.date_closed IS NOT NULL THEN 1
    WHEN UPPER(rc.crime_status) LIKE '%CLOSE%' THEN 1
    ELSE 0
  END AS is_closed,
  CASE
    -- Escalation inferred from status text.
    WHEN UPPER(rc.crime_status) LIKE '%ESCALAT%' THEN 1
    ELSE 0
  END AS is_escalated
FROM pl_reported_crime rc
LEFT JOIN pl_station st ON st.station_id = rc.fk2_station_id
LEFT JOIN pl_area ar ON ar.area_id = st.fk1_area_id
LEFT JOIN pl_crime_type ct ON ct.crime_type_id = rc.fk1_crime_type_id
LEFT JOIN (
  -- lead_police_officer stores the LEAD EMP_ID (not Y/N)
  -- Aggregation ensures one lead_emp_id per reported_crime_id.
  SELECT s_reported_crime_id AS reported_crime_id,
         MAX(lead_police_officer) AS lead_emp_id
  FROM pl_work_allocation
  GROUP BY s_reported_crime_id
) lo ON lo.reported_crime_id = rc.reported_crime_id
LEFT JOIN pl_police_employee pe ON pe.emp_id = lo.lead_emp_id
LEFT JOIN (
  -- PL_STATEMENT columns are s_reported_crime_id, d_witness_id
  -- Distinct witness count per crime to avoid duplicate witness statements inflating totals.
  SELECT s_reported_crime_id AS reported_crime_id,
         COUNT(DISTINCT d_witness_id) AS witness_cnt
  FROM pl_statement
  GROUP BY s_reported_crime_id
) ws ON ws.reported_crime_id = rc.reported_crime_id;

----------------------------------------------------------------
-- Load PSW data (crime_register and related tables) into unified staging.
-- - reported_crime_id uses an offset (+1,000,000) to prevent collision with PRCS IDs.
-- - station/location concept differs; station_name is derived from location fields.
-- - witness metrics are not available here and are set to 0.
----------------------------------------------------------------

INSERT INTO STG_CRIME_MERGED (
  source_system, source_record_id, reported_crime_id,
  reported_date, closed_date, crime_status,
  station_id, station_name, area_id, area_name,
  crime_type_id, crime_type_desc,
  emp_id, emp_name, emp_grade,
  witness_count, has_witness, is_closed, is_escalated
)
SELECT
  'PSW' AS source_system,
  cr.crime_id AS source_record_id,
  1000000 + cr.crime_id AS reported_crime_id,

  cr.reported_date AS reported_date,
  cr.closed_date   AS closed_date,
  cr.crime_status,

  NULL AS station_id,
  -- no location_name in PSW; use city/street/postcode as “station_name”
  TRIM(NVL(loc.city_name,'') || ' ' || NVL(loc.street_name,'') || ' ' || NVL(loc.post_code,'')) AS station_name,
  reg.region_id AS area_id,
  reg.region_name AS area_name,

  NULL AS crime_type_id,
  cr.crime_type AS crime_type_desc,

  off.officer_id AS emp_id,
  TRIM(off.first_name || ' ' || NVL(off.middle_name,'') || ' ' || off.last_name) AS emp_name,
  off.rank AS emp_grade,

  0 AS witness_count,
  0 AS has_witness,
  CASE
    -- Closed if explicit close date exists OR status text implies closed.
    WHEN cr.closed_date IS NOT NULL THEN 1
    WHEN UPPER(cr.crime_status) LIKE '%CLOSE%' THEN 1
    ELSE 0
  END AS is_closed,
  CASE
    -- Escalation inferred from status text.
    WHEN UPPER(cr.crime_status) LIKE '%ESCALAT%' THEN 1
    ELSE 0
  END AS is_escalated
FROM crime_register cr
LEFT JOIN location loc ON loc.location_id = cr.location_id
LEFT JOIN region reg ON reg.region_id = loc.region_id
LEFT JOIN officer off ON off.officer_id = cr.detective_id;
