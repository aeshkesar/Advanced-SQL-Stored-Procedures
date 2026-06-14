-- =============================================
-- Function         : fn_cohort_retention
-- Author           : Aeshita Kesarwani
-- Created          : June 2026
-- Database         : PostgreSQL 14+
-- Description      : Weekly cohort retention analysis.
--                    Groups customers by their first purchase week
--                    and tracks how many return in subsequent weeks.
-- Parameters       : p_start_date DATE, p_end_date DATE
-- Returns          : TABLE of cohort_week, period_number, customers, retention_pct
-- =============================================

CREATE OR REPLACE FUNCTION fn_cohort_retention(
    p_start_date DATE,
    p_end_date   DATE
)
RETURNS TABLE (
    cohort_week       DATE,
    period_number     INT,
    cohort_size       BIGINT,
    active_customers  BIGINT,
    retention_pct     NUMERIC(5,2)
)
LANGUAGE sql
STABLE
AS $$

WITH

-- Step 1: First purchase date per customer
first_purchase AS (
    SELECT
        customer_id,
        MIN(order_date)                                        AS first_order_date,
        DATE_TRUNC('week', MIN(order_date))::DATE              AS cohort_week
    FROM orders
    WHERE order_date BETWEEN p_start_date AND p_end_date
      AND status != 'Cancelled'
    GROUP BY customer_id
),

-- Step 2: All order weeks per customer
order_weeks AS (
    SELECT DISTINCT
        o.customer_id,
        DATE_TRUNC('week', o.order_date)::DATE                 AS order_week
    FROM orders o
    WHERE o.order_date BETWEEN p_start_date AND p_end_date
      AND o.status != 'Cancelled'
),

-- Step 3: Cohort size (customers in each cohort week)
cohort_sizes AS (
    SELECT
        cohort_week,
        COUNT(DISTINCT customer_id)                             AS cohort_size
    FROM first_purchase
    GROUP BY cohort_week
),

-- Step 4: Map each customer's activity to period relative to cohort week
cohort_activity AS (
    SELECT
        fp.cohort_week,
        (DATE_PART('day', ow.order_week - fp.cohort_week) / 7)::INT AS period_number,
        COUNT(DISTINCT fp.customer_id)                          AS active_customers
    FROM first_purchase fp
    INNER JOIN order_weeks ow USING (customer_id)
    GROUP BY fp.cohort_week, period_number
)

-- Step 5: Final output with retention %
SELECT
    ca.cohort_week,
    ca.period_number,
    cs.cohort_size,
    ca.active_customers,
    ROUND(ca.active_customers * 100.0 / NULLIF(cs.cohort_size, 0), 2) AS retention_pct
FROM cohort_activity ca
INNER JOIN cohort_sizes cs USING (cohort_week)
ORDER BY ca.cohort_week, ca.period_number;

$$;

-- =============================================
-- USAGE EXAMPLE
-- SELECT * FROM fn_cohort_retention('2024-01-01', '2024-12-31');
--
-- PIVOT for dashboard (optional):
-- SELECT cohort_week,
--        MAX(CASE WHEN period_number = 0 THEN retention_pct END) AS "Week 0",
--        MAX(CASE WHEN period_number = 1 THEN retention_pct END) AS "Week 1",
--        MAX(CASE WHEN period_number = 2 THEN retention_pct END) AS "Week 2",
--        MAX(CASE WHEN period_number = 4 THEN retention_pct END) AS "Week 4"
-- FROM fn_cohort_retention('2024-01-01', '2024-12-31')
-- GROUP BY cohort_week ORDER BY cohort_week;
-- =============================================
