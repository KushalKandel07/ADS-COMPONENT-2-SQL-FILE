-- =====================================================
-- STEP 4: ANALYTICS PACKAGES (KPI + Refresh + Report)
-- Corrected for DIM_TIME: year_number, month_number
-- Corrected logging: SQLERRM handled via PL/SQL variable

-- =====================================================
-- PACKAGE 1: KPI FUNCTIONS
-- =====================================================
CREATE OR REPLACE PACKAGE pkg_dp_kpi AS

    FUNCTION fn_witness_effectiveness_pct(
        p_year        IN NUMBER,
        p_month       IN NUMBER DEFAULT NULL,
        p_station_key IN NUMBER DEFAULT NULL
    ) RETURN NUMBER;

    FUNCTION fn_closure_rate_pct(
        p_year        IN NUMBER,
        p_month       IN NUMBER DEFAULT NULL,
        p_station_key IN NUMBER DEFAULT NULL
    ) RETURN NUMBER;

END pkg_dp_kpi;
/
SHOW ERRORS;


CREATE OR REPLACE PACKAGE BODY pkg_dp_kpi AS

    FUNCTION fn_witness_effectiveness_pct(
        p_year        IN NUMBER,
        p_month       IN NUMBER DEFAULT NULL,
        p_station_key IN NUMBER DEFAULT NULL
    ) RETURN NUMBER IS
        v_pct NUMBER;
    BEGIN
        SELECT
            CASE
                WHEN SUM(CASE WHEN f.has_witness = pkg_dp_const.c_yes THEN 1 ELSE 0 END) = 0 THEN 0
                ELSE
                    ( SUM(CASE WHEN f.has_witness = pkg_dp_const.c_yes AND f.is_closed = pkg_dp_const.c_yes THEN 1 ELSE 0 END)
                      / SUM(CASE WHEN f.has_witness = pkg_dp_const.c_yes THEN 1 ELSE 0 END) ) * 100
            END
        INTO v_pct
        FROM fact_crime_witness f
        JOIN dim_time t
            ON t.time_key = f.time_key
        WHERE t.year_number = p_year
          AND (p_month IS NULL OR t.month_number = p_month)
          AND (p_station_key IS NULL OR f.station_key = p_station_key);

        RETURN ROUND(v_pct, 2);
    END fn_witness_effectiveness_pct;


    FUNCTION fn_closure_rate_pct(
        p_year        IN NUMBER,
        p_month       IN NUMBER DEFAULT NULL,
        p_station_key IN NUMBER DEFAULT NULL
    ) RETURN NUMBER IS
        v_pct NUMBER;
    BEGIN
        SELECT
            CASE
                WHEN COUNT(*) = 0 THEN 0
                ELSE ( SUM(CASE WHEN f.is_closed = pkg_dp_const.c_yes THEN 1 ELSE 0 END) / COUNT(*) ) * 100
            END
        INTO v_pct
        FROM fact_crime_witness f
        JOIN dim_time t
            ON t.time_key = f.time_key
        WHERE t.year_number = p_year
          AND (p_month IS NULL OR t.month_number = p_month)
          AND (p_station_key IS NULL OR f.station_key = p_station_key);

        RETURN ROUND(v_pct, 2);
    END fn_closure_rate_pct;

END pkg_dp_kpi;
/
SHOW ERRORS;


-- =====================================================
-- PACKAGE 2: REFRESH PROCEDURE (MERGE + LOGGING)
-- =====================================================
CREATE OR REPLACE PACKAGE pkg_dp_refresh AS
    PROCEDURE pr_refresh_kpi_summary(
        p_year  IN NUMBER,
        p_month IN NUMBER DEFAULT NULL
    );
END pkg_dp_refresh;
/
SHOW ERRORS;


CREATE OR REPLACE PACKAGE BODY pkg_dp_refresh AS

    PROCEDURE pr_refresh_kpi_summary(
        p_year  IN NUMBER,
        p_month IN NUMBER DEFAULT NULL
    ) IS
        v_rows NUMBER := 0;
        v_err  VARCHAR2(4000);
    BEGIN
        MERGE INTO dp_crime_kpi_summary s
        USING (
            SELECT
                t.year_number  AS year_num,
                t.month_number AS month_num,
                f.station_key,
                f.crime_type_key,
                COUNT(*) AS total_crimes,
                SUM(CASE WHEN f.has_witness = pkg_dp_const.c_yes THEN 1 ELSE 0 END) AS witness_crimes,
                SUM(CASE WHEN f.is_closed   = pkg_dp_const.c_yes THEN 1 ELSE 0 END) AS closed_crimes,
                SUM(CASE WHEN f.has_witness = pkg_dp_const.c_yes AND f.is_closed = pkg_dp_const.c_yes THEN 1 ELSE 0 END) AS witness_closed
            FROM fact_crime_witness f
            JOIN dim_time t
                ON t.time_key = f.time_key
            WHERE t.year_number = p_year
              AND (p_month IS NULL OR t.month_number = p_month)
            GROUP BY t.year_number, t.month_number, f.station_key, f.crime_type_key
        ) x
        ON (
            s.year_num = x.year_num
            AND s.month_num = x.month_num
            AND s.station_key = x.station_key
            AND s.crime_type_key = x.crime_type_key
        )
        WHEN MATCHED THEN UPDATE SET
            s.total_crimes = x.total_crimes,
            s.witness_crimes = x.witness_crimes,
            s.closed_crimes = x.closed_crimes,
            s.witness_closed = x.witness_closed,
            s.witness_effectiveness_pct =
                CASE
                    WHEN x.witness_crimes = 0 THEN 0
                    ELSE ROUND((x.witness_closed / x.witness_crimes) * 100, 2)
                END,
            s.last_refresh_ts = SYSTIMESTAMP
        WHEN NOT MATCHED THEN INSERT (
            year_num, month_num, station_key, crime_type_key,
            total_crimes, witness_crimes, closed_crimes, witness_closed,
            witness_effectiveness_pct, last_refresh_ts
        ) VALUES (
            x.year_num, x.month_num, x.station_key, x.crime_type_key,
            x.total_crimes, x.witness_crimes, x.closed_crimes, x.witness_closed,
            CASE
                WHEN x.witness_crimes = 0 THEN 0
                ELSE ROUND((x.witness_closed / x.witness_crimes) * 100, 2)
            END,
            SYSTIMESTAMP
        );

        v_rows := SQL%ROWCOUNT;

        INSERT INTO dp_refresh_log (refresh_id, refresh_year, refresh_month, rows_merged, status, message)
        VALUES (seq_dp_refresh.NEXTVAL, p_year, p_month, v_rows, 'SUCCESS', 'KPI summary refreshed successfully');

        COMMIT;

    EXCEPTION
        WHEN OTHERS THEN
            v_err := SQLERRM;

            INSERT INTO dp_refresh_log (refresh_id, refresh_year, refresh_month, rows_merged, status, message)
            VALUES (seq_dp_refresh.NEXTVAL, p_year, p_month, 0, 'FAILED', v_err);

            ROLLBACK;
            RAISE;
    END pr_refresh_kpi_summary;

END pkg_dp_refresh;
/
SHOW ERRORS;


-- =====================================================
-- PACKAGE 3: REPORT API (REF CURSOR)
-- =====================================================
CREATE OR REPLACE PACKAGE pkg_dp_report AS
    PROCEDURE pr_kpi_report(
        p_year  IN NUMBER,
        p_month IN NUMBER DEFAULT NULL,
        p_rc    OUT SYS_REFCURSOR
    );
END pkg_dp_report;
/
SHOW ERRORS;


CREATE OR REPLACE PACKAGE BODY pkg_dp_report AS

    PROCEDURE pr_kpi_report(
        p_year  IN NUMBER,
        p_month IN NUMBER DEFAULT NULL,
        p_rc    OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN p_rc FOR
            SELECT
                s.year_num,
                s.month_num,
                ds.station_name,
                dct.crime_type_desc,
                s.total_crimes,
                s.witness_crimes,
                s.closed_crimes,
                s.witness_closed,
                s.witness_effectiveness_pct,
                s.last_refresh_ts
            FROM dp_crime_kpi_summary s
            JOIN dim_station ds
                ON ds.station_key = s.station_key
            JOIN dim_crime_type dct
                ON dct.crime_type_key = s.crime_type_key
            WHERE s.year_num = p_year
              AND (p_month IS NULL OR s.month_num = p_month)
            ORDER BY s.total_crimes DESC;
    END pr_kpi_report;

END pkg_dp_report;
/
SHOW ERRORS;


-- ===============================
-- VERIFICATION (SCREENSHOT THIS)
-- ===============================
SELECT object_name, object_type, status
FROM user_objects
WHERE object_name IN ('PKG_DP_KPI','PKG_DP_REFRESH','PKG_DP_REPORT')
ORDER BY object_name, object_type;
