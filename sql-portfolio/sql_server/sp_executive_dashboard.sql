-- =============================================
-- Stored Procedure : sp_executive_dashboard
-- Author           : Aeshita Kesarwani
-- Created          : June 2026
-- Description      : Single-call procedure returning 4 result sets
--                    for an executive Power BI dashboard:
--                      1. Period KPIs (revenue, orders, customers)
--                      2. Top 10 products by revenue
--                      3. Regional breakdown
--                      4. Sales rep performance
-- Parameters       : @StartDate DATE, @EndDate DATE
-- =============================================

USE SalesDB;
GO

IF OBJECT_ID('dbo.sp_executive_dashboard', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_executive_dashboard;
GO

CREATE PROCEDURE dbo.sp_executive_dashboard
    @StartDate DATE,
    @EndDate   DATE
AS
BEGIN
    SET NOCOUNT ON;

    IF @StartDate > @EndDate
    BEGIN
        RAISERROR('StartDate must be before EndDate.', 16, 1);
        RETURN;
    END;

    BEGIN TRY

        -- ----------------------------------------
        -- Result Set 1: Period-level KPIs
        -- ----------------------------------------
        WITH PeriodKPIs AS (
            SELECT
                COUNT(DISTINCT o.order_id)                       AS total_orders,
                COUNT(DISTINCT o.customer_id)                    AS unique_customers,
                ROUND(SUM(oi.quantity * oi.unit_price), 2)       AS gross_revenue,
                ROUND(SUM(oi.quantity * oi.unit_price
                    * (1 - oi.discount_pct / 100.0)), 2)         AS net_revenue,
                ROUND(SUM(oi.quantity * oi.unit_price
                    * oi.discount_pct / 100.0), 2)               AS total_discounts,
                SUM(oi.quantity)                                  AS total_units_sold,
                ROUND(AVG(oi.quantity * oi.unit_price), 2)       AS avg_item_value
            FROM dbo.orders o
            INNER JOIN dbo.order_items oi ON o.order_id = oi.order_id
            WHERE o.order_date BETWEEN @StartDate AND @EndDate
              AND o.status != 'Cancelled'
        ),
        PriorKPIs AS (
            SELECT
                ROUND(SUM(oi.quantity * oi.unit_price
                    * (1 - oi.discount_pct / 100.0)), 2)         AS prior_net_revenue,
                COUNT(DISTINCT o.order_id)                        AS prior_orders
            FROM dbo.orders o
            INNER JOIN dbo.order_items oi ON o.order_id = oi.order_id
            WHERE o.order_date BETWEEN DATEADD(YEAR, -1, @StartDate)
                                   AND DATEADD(YEAR, -1, @EndDate)
              AND o.status != 'Cancelled'
        )
        SELECT
            p.*,
            pr.prior_net_revenue,
            ROUND((p.net_revenue - pr.prior_net_revenue)
                / NULLIF(pr.prior_net_revenue, 0) * 100.0, 2)   AS yoy_growth_pct,
            ROUND(p.net_revenue / NULLIF(p.total_orders, 0), 2) AS avg_order_value,
            @StartDate AS period_start,
            @EndDate   AS period_end
        FROM PeriodKPIs p
        CROSS JOIN PriorKPIs pr;

        -- ----------------------------------------
        -- Result Set 2: Top 10 Products by Revenue
        -- ----------------------------------------
        SELECT TOP 10
            p.product_id,
            p.product_name,
            p.category,
            SUM(oi.quantity)                                AS units_sold,
            ROUND(SUM(oi.quantity * oi.unit_price), 2)     AS gross_revenue,
            ROUND(SUM(oi.quantity * oi.unit_price
                * (1 - oi.discount_pct / 100.0)), 2)       AS net_revenue,
            ROUND(
                SUM(oi.quantity * oi.unit_price
                    * (1 - oi.discount_pct / 100.0))
                / SUM(SUM(oi.quantity * oi.unit_price
                    * (1 - oi.discount_pct / 100.0)))
                    OVER () * 100.0, 2)                     AS pct_of_total_revenue,
            RANK() OVER (
                ORDER BY SUM(oi.quantity * oi.unit_price) DESC
            )                                               AS revenue_rank
        FROM dbo.order_items oi
        INNER JOIN dbo.orders o   ON oi.order_id   = o.order_id
        INNER JOIN dbo.products p ON oi.product_id = p.product_id
        WHERE o.order_date BETWEEN @StartDate AND @EndDate
          AND o.status != 'Cancelled'
        GROUP BY p.product_id, p.product_name, p.category
        ORDER BY net_revenue DESC;

        -- ----------------------------------------
        -- Result Set 3: Regional Breakdown
        -- ----------------------------------------
        SELECT
            c.region,
            c.city,
            COUNT(DISTINCT o.order_id)                      AS total_orders,
            COUNT(DISTINCT o.customer_id)                   AS unique_customers,
            ROUND(SUM(oi.quantity * oi.unit_price
                * (1 - oi.discount_pct / 100.0)), 2)       AS net_revenue,
            DENSE_RANK() OVER (
                ORDER BY SUM(oi.quantity * oi.unit_price) DESC
            )                                               AS region_rank
        FROM dbo.orders o
        INNER JOIN dbo.order_items oi ON o.order_id    = oi.order_id
        INNER JOIN dbo.customers c    ON o.customer_id = c.customer_id
        WHERE o.order_date BETWEEN @StartDate AND @EndDate
          AND o.status != 'Cancelled'
        GROUP BY c.region, c.city
        ORDER BY net_revenue DESC;

        -- ----------------------------------------
        -- Result Set 4: Sales Rep Performance
        -- ----------------------------------------
        SELECT
            e.employee_id,
            e.employee_name,
            e.region,
            COUNT(DISTINCT o.order_id)                      AS total_orders,
            COUNT(DISTINCT o.customer_id)                   AS customers_served,
            ROUND(SUM(oi.quantity * oi.unit_price
                * (1 - oi.discount_pct / 100.0)), 2)       AS net_revenue,
            ROUND(AVG(oi.quantity * oi.unit_price), 2)     AS avg_deal_size,
            RANK() OVER (
                ORDER BY SUM(oi.quantity * oi.unit_price) DESC
            )                                               AS performance_rank
        FROM dbo.orders o
        INNER JOIN dbo.order_items oi ON o.order_id    = oi.order_id
        INNER JOIN dbo.employees e    ON o.employee_id = e.employee_id
        WHERE o.order_date BETWEEN @StartDate AND @EndDate
          AND o.status != 'Cancelled'
        GROUP BY e.employee_id, e.employee_name, e.region
        ORDER BY net_revenue DESC;

    END TRY
    BEGIN CATCH
        SELECT
            ERROR_NUMBER()    AS error_number,
            ERROR_MESSAGE()   AS error_message,
            ERROR_PROCEDURE() AS error_procedure,
            ERROR_LINE()      AS error_line;
    END CATCH;
END;
GO

-- =============================================
-- USAGE EXAMPLE
-- EXEC dbo.sp_executive_dashboard
--     @StartDate = '2024-01-01',
--     @EndDate   = '2024-12-31';
-- =============================================
