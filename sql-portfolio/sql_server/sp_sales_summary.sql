-- =============================================
-- Stored Procedure : sp_sales_summary
-- Author           : Aeshita Kesarwani
-- Created          : June 2026
-- Description      : Calculates monthly sales KPIs including
--                    revenue, order count, AOV, and YoY % change.
--                    Designed for Power BI / executive reporting.
-- Parameters       : @StartDate DATE, @EndDate DATE
-- =============================================

USE SalesDB;
GO

IF OBJECT_ID('dbo.sp_sales_summary', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_sales_summary;
GO

CREATE PROCEDURE dbo.sp_sales_summary
    @StartDate DATE,
    @EndDate   DATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Validate inputs
    IF @StartDate IS NULL OR @EndDate IS NULL
    BEGIN
        RAISERROR('StartDate and EndDate cannot be NULL.', 16, 1);
        RETURN;
    END;

    IF @StartDate > @EndDate
    BEGIN
        RAISERROR('StartDate must be earlier than EndDate.', 16, 1);
        RETURN;
    END;

    BEGIN TRY

        -- Step 1: Monthly aggregates for current period
        WITH MonthlyStats AS (
            SELECT
                YEAR(o.order_date)                          AS sale_year,
                MONTH(o.order_date)                         AS sale_month,
                DATENAME(MONTH, o.order_date)               AS month_name,
                COUNT(DISTINCT o.order_id)                  AS total_orders,
                SUM(oi.quantity * oi.unit_price)            AS total_revenue,
                SUM(oi.quantity * oi.unit_price * oi.discount_pct / 100.0)
                                                            AS total_discount,
                COUNT(DISTINCT o.customer_id)               AS unique_customers
            FROM dbo.orders o
            INNER JOIN dbo.order_items oi ON o.order_id = oi.order_id
            WHERE o.order_date BETWEEN @StartDate AND @EndDate
              AND o.status != 'Cancelled'
            GROUP BY
                YEAR(o.order_date),
                MONTH(o.order_date),
                DATENAME(MONTH, o.order_date)
        ),

        -- Step 2: Same months one year prior (for YoY)
        PriorYear AS (
            SELECT
                YEAR(o.order_date)               AS sale_year,
                MONTH(o.order_date)              AS sale_month,
                SUM(oi.quantity * oi.unit_price) AS prior_revenue,
                COUNT(DISTINCT o.order_id)       AS prior_orders
            FROM dbo.orders o
            INNER JOIN dbo.order_items oi ON o.order_id = oi.order_id
            WHERE o.order_date BETWEEN DATEADD(YEAR, -1, @StartDate)
                                   AND DATEADD(YEAR, -1, @EndDate)
              AND o.status != 'Cancelled'
            GROUP BY
                YEAR(o.order_date),
                MONTH(o.order_date)
        ),

        -- Step 3: Combine and compute derived metrics
        Final AS (
            SELECT
                ms.sale_year,
                ms.sale_month,
                ms.month_name,
                ms.total_orders,
                ms.total_revenue,
                ms.total_discount,
                ms.unique_customers,
                ROUND(ms.total_revenue / NULLIF(ms.total_orders, 0), 2)        AS avg_order_value,
                ROUND(ms.total_revenue / NULLIF(ms.unique_customers, 0), 2)    AS revenue_per_customer,
                py.prior_revenue,
                py.prior_orders,
                -- YoY Revenue Growth %
                ROUND(
                    (ms.total_revenue - py.prior_revenue)
                    / NULLIF(py.prior_revenue, 0) * 100.0, 2
                )                                                               AS yoy_revenue_pct,
                -- Month-over-Month Revenue (window function)
                LAG(ms.total_revenue) OVER (
                    ORDER BY ms.sale_year, ms.sale_month
                )                                                               AS prev_month_revenue,
                ROUND(
                    (ms.total_revenue - LAG(ms.total_revenue) OVER (
                        ORDER BY ms.sale_year, ms.sale_month))
                    / NULLIF(LAG(ms.total_revenue) OVER (
                        ORDER BY ms.sale_year, ms.sale_month), 0) * 100.0, 2
                )                                                               AS mom_revenue_pct,
                -- Cumulative revenue (running total)
                SUM(ms.total_revenue) OVER (
                    ORDER BY ms.sale_year, ms.sale_month
                    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
                )                                                               AS cumulative_revenue
            FROM MonthlyStats ms
            LEFT JOIN PriorYear py
                ON py.sale_year  = ms.sale_year - 1
               AND py.sale_month = ms.sale_month
        )

        -- Final output
        SELECT
            sale_year,
            sale_month,
            month_name,
            total_orders,
            ROUND(total_revenue, 2)         AS total_revenue,
            ROUND(total_discount, 2)        AS total_discount,
            unique_customers,
            avg_order_value,
            revenue_per_customer,
            yoy_revenue_pct,
            mom_revenue_pct,
            ROUND(cumulative_revenue, 2)    AS cumulative_revenue
        FROM Final
        ORDER BY sale_year, sale_month;

    END TRY
    BEGIN CATCH
        SELECT
            ERROR_NUMBER()    AS error_number,
            ERROR_SEVERITY()  AS error_severity,
            ERROR_MESSAGE()   AS error_message,
            ERROR_PROCEDURE() AS error_procedure,
            ERROR_LINE()      AS error_line;
    END CATCH;
END;
GO

-- =============================================
-- USAGE EXAMPLE
-- EXEC dbo.sp_sales_summary @StartDate = '2024-01-01', @EndDate = '2024-12-31';
-- =============================================
