-- =============================================
-- Function         : fn_running_totals
-- Author           : Aeshita Kesarwani
-- Created          : June 2026
-- Database         : PostgreSQL 14+
-- Description      : Computes running revenue totals, moving averages,
--                    and rank by region — useful for trend line visuals
--                    in Power BI / Tableau dashboards.
-- Parameters       : p_start_date DATE, p_end_date DATE
-- Returns          : TABLE
-- =============================================

CREATE OR REPLACE FUNCTION fn_running_totals(
    p_start_date DATE,
    p_end_date   DATE
)
RETURNS TABLE (
    sale_date             DATE,
    region                TEXT,
    daily_revenue         NUMERIC(12,2),
    running_total         NUMERIC(12,2),
    moving_avg_7d         NUMERIC(12,2),
    pct_of_period_total   NUMERIC(5,2),
    daily_rank_in_region  INT
)
LANGUAGE sql
STABLE
AS $$

WITH

-- Step 1: Daily revenue by region
daily_by_region AS (
    SELECT
        o.order_date::DATE                                      AS sale_date,
        c.region,
        ROUND(SUM(oi.quantity * oi.unit_price
            * (1 - oi.discount_pct / 100.0)), 2)               AS daily_revenue
    FROM orders o
    INNER JOIN order_items oi ON o.order_id    = oi.order_id
    INNER JOIN customers c    ON o.customer_id = c.customer_id
    WHERE o.order_date BETWEEN p_start_date AND p_end_date
      AND o.status != 'Cancelled'
    GROUP BY o.order_date, c.region
),

-- Step 2: Period total per region (for % calculation)
region_totals AS (
    SELECT
        region,
        SUM(daily_revenue)                                      AS period_total
    FROM daily_by_region
    GROUP BY region
)

SELECT
    dbr.sale_date,
    dbr.region::TEXT,
    dbr.daily_revenue,
    -- Running total within region, ordered by date
    SUM(dbr.daily_revenue) OVER (
        PARTITION BY dbr.region
        ORDER BY dbr.sale_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )                                                           AS running_total,
    -- 7-day moving average within region
    ROUND(
        AVG(dbr.daily_revenue) OVER (
            PARTITION BY dbr.region
            ORDER BY dbr.sale_date
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ), 2
    )                                                           AS moving_avg_7d,
    -- % of region's total revenue this day represents
    ROUND(dbr.daily_revenue * 100.0 / NULLIF(rt.period_total, 0), 2)
                                                                AS pct_of_period_total,
    -- Daily rank within region (highest revenue day = 1)
    RANK() OVER (
        PARTITION BY dbr.region
        ORDER BY dbr.daily_revenue DESC
    )::INT                                                      AS daily_rank_in_region
FROM daily_by_region dbr
INNER JOIN region_totals rt USING (region)
ORDER BY dbr.region, dbr.sale_date;

$$;

-- =============================================
-- USAGE EXAMPLE
-- SELECT * FROM fn_running_totals('2024-01-01', '2024-12-31');
--
-- Filter to one region:
-- SELECT * FROM fn_running_totals('2024-01-01', '2024-12-31')
-- WHERE region = 'North';
-- =============================================
