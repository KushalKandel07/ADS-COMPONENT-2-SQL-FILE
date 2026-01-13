-- =====================================================
-- STEP 5: TESTING SCRIPT (Data Product Demonstration)


SET SERVEROUTPUT ON;

-- -----------------------------------------------------
-- A) Verify DIM_TIME structure (screenshot)
-- -----------------------------------------------------
DESC dim_time;

-- -----------------------------------------------------
-- B) Choose existing keys 
-- -----------------------------------------------------
SELECT time_key, year_number, month_number
FROM dim_time
FETCH FIRST 10 ROWS ONLY;

SELECT station_key, station_name
FROM dim_station
FETCH FIRST 10 ROWS ONLY;

SELECT crime_type_key, crime_type_desc
FROM dim_crime_type
FETCH FIRST 10 ROWS ONLY;

-- -----------------------------------------------------
-- C) Cleanup old test record
-- -----------------------------------------------------
DELETE FROM fact_crime_witness
WHERE reported_crime_id = 8888888888;
COMMIT;

-- -----------------------------------------------------
-- D) Insert test record (tests BEFORE trigger + AFTER trigger)
-- -----------------------------------------------------
INSERT INTO fact_crime_witness (
    fact_crime_key,
    time_key,
    station_key,
    crime_type_key,
    officer_key,
    reported_crime_id,
    witness_count,
    has_witness,
    is_closed,
    reported_date,
    closed_date
) VALUES (
    seq_fact_crime.NEXTVAL,
    101,          -- <-- real time_key
    5,            -- <-- real station_key
    3,            -- <-- real crime_type_key
    NULL,
    8888888888,
    2,
    0,
    0,
    NULL,
    NULL
);

COMMIT;


-- -----------------------------------------------------
-- E) Proof: validation trigger standardised values (screenshot)
-- -----------------------------------------------------
SELECT fact_crime_key, reported_crime_id,
       witness_count, has_witness, is_closed,
       reported_date, closed_date
FROM fact_crime_witness
WHERE reported_crime_id = 8888888888;

-- -----------------------------------------------------
-- F) Proof: audit trigger wrote log row 
-- -----------------------------------------------------
SELECT audit_id, audit_ts, action_type, table_name, pk_value,
       old_witness_cnt, new_witness_cnt,
       old_has_witness, new_has_witness
FROM dp_fact_audit_log
WHERE pk_value = (SELECT fact_crime_key
                  FROM fact_crime_witness
                  WHERE reported_crime_id = 8888888888)
ORDER BY audit_id DESC;

-- -----------------------------------------------------
-- G) Pick a year/month that exists 
-- -----------------------------------------------------
SELECT DISTINCT year_number
FROM dim_time
ORDER BY year_number;

-- Optionally choose a year/month pair:
SELECT year_number, month_number, COUNT(*) AS time_rows
FROM dim_time
GROUP BY year_number, month_number
ORDER BY year_number, month_number;

-- -----------------------------------------------------
-- H) Test KPI functions 
-- -----------------------------------------------------
SELECT pkg_dp_kpi.fn_witness_effectiveness_pct(2024, NULL, NULL) AS witness_eff_pct
FROM dual;

SELECT pkg_dp_kpi.fn_closure_rate_pct(2024, NULL, NULL) AS closure_rate_pct
FROM dual;

-- -----------------------------------------------------
-- I) Refresh KPI summary table (tests procedure + logging)
-- -----------------------------------------------------
EXEC pkg_dp_refresh.pr_refresh_kpi_summary(p_year => 2024, p_month => NULL);

SELECT COUNT(*) AS summary_rows_2024
FROM dp_crime_kpi_summary
WHERE year_num = 2024;

SELECT *
FROM dp_refresh_log
ORDER BY refresh_id DESC
FETCH FIRST 5 ROWS ONLY;

-- -----------------------------------------------------
-- J) Test report REF CURSOR (SQL Developer)

-- -----------------------------------------------------
VAR rc REFCURSOR;
EXEC pkg_dp_report.pr_kpi_report(2024, NULL, :rc);
PRINT rc;

-- -----------------------------------------------------
-- K) Optional: Update the test record (tests UPDATE auditing)
-
-- -----------------------------------------------------
UPDATE fact_crime_witness
SET witness_count = 0
WHERE reported_crime_id = 8888888888;
COMMIT;

SELECT fact_crime_key, reported_crime_id, witness_count, has_witness
FROM fact_crime_witness
WHERE reported_crime_id = 8888888888;

SELECT audit_id, audit_ts, action_type, pk_value,
       old_witness_cnt, new_witness_cnt,
       old_has_witness, new_has_witness
FROM dp_fact_audit_log
WHERE pk_value = (SELECT fact_crime_key
                  FROM fact_crime_witness
                  WHERE reported_crime_id = 8888888888)
ORDER BY audit_id DESC
FETCH FIRST 5 ROWS ONLY;
