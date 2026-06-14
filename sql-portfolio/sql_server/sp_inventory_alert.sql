-- =============================================
-- Stored Procedure : sp_inventory_alert
-- Author           : Aeshita Kesarwani
-- Created          : June 2026
-- Description      : Identifies products below reorder threshold.
--                    Calculates avg daily sales velocity and
--                    estimated days of stock remaining.
--                    Suitable for automated email alerts or BI dashboards.
-- Parameters       : @LookbackDays INT   (sales velocity window, default 30)
--                    @AlertOnly    BIT   (1 = return only critical stock, 0 = all)
-- =============================================

USE SalesDB;
GO

IF OBJECT_ID('dbo.sp_inventory_alert', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_inventory_alert;
GO

CREATE PROCEDURE dbo.sp_inventory_alert
    @LookbackDays INT = 30,
    @AlertOnly    BIT = 1
AS
BEGIN
    SET NOCOUNT ON;

    IF @LookbackDays <= 0
    BEGIN
        RAISERROR('@LookbackDays must be a positive integer.', 16, 1);
        RETURN;
    END;

    BEGIN TRY

        DECLARE @AsOf DATE = CAST(GETDATE() AS DATE);
        DECLARE @SinceDate DATE = DATEADD(DAY, -@LookbackDays, @AsOf);

        -- Step 1: Sales velocity per product
        WITH SalesVelocity AS (
            SELECT
                oi.product_id,
                SUM(oi.quantity)                              AS units_sold,
                ROUND(
                    SUM(oi.quantity) * 1.0 / @LookbackDays, 2
                )                                             AS avg_daily_units
            FROM dbo.order_items oi
            INNER JOIN dbo.orders o ON oi.order_id = o.order_id
            WHERE o.order_date BETWEEN @SinceDate AND @AsOf
              AND o.status != 'Cancelled'
            GROUP BY oi.product_id
        ),

        -- Step 2: Current inventory + reorder info
        InventoryStatus AS (
            SELECT
                p.product_id,
                p.product_name,
                p.category,
                p.supplier_id,
                s.supplier_name,
                i.quantity_on_hand,
                p.reorder_point,
                p.reorder_quantity,
                p.unit_cost,
                COALESCE(sv.avg_daily_units, 0)             AS avg_daily_units,
                COALESCE(sv.units_sold, 0)                  AS units_sold_in_window,
                -- Days of stock remaining
                CASE
                    WHEN COALESCE(sv.avg_daily_units, 0) = 0
                        THEN NULL   -- no recent sales, can't estimate
                    ELSE
                        FLOOR(i.quantity_on_hand / sv.avg_daily_units)
                END                                          AS days_of_stock_remaining,
                -- Reorder cost estimate
                ROUND(p.reorder_quantity * p.unit_cost, 2)  AS reorder_cost_estimate,
                -- Status flag
                CASE
                    WHEN i.quantity_on_hand = 0              THEN 'Out of Stock'
                    WHEN i.quantity_on_hand <= p.reorder_point
                                                             THEN 'Critical — Reorder Now'
                    WHEN i.quantity_on_hand <= p.reorder_point * 1.5
                                                             THEN 'Low Stock — Watch'
                    ELSE                                          'Sufficient'
                END                                          AS stock_status,
                -- Priority rank (for dashboard sorting)
                ROW_NUMBER() OVER (
                    ORDER BY
                        CASE WHEN i.quantity_on_hand = 0 THEN 0 ELSE 1 END,
                        i.quantity_on_hand ASC
                )                                            AS alert_priority
            FROM dbo.products p
            INNER JOIN dbo.inventory i  ON p.product_id = i.product_id
            LEFT  JOIN dbo.suppliers s  ON p.supplier_id = s.supplier_id
            LEFT  JOIN SalesVelocity sv ON p.product_id  = sv.product_id
        )

        SELECT
            alert_priority,
            product_id,
            product_name,
            category,
            supplier_name,
            quantity_on_hand,
            reorder_point,
            reorder_quantity,
            avg_daily_units,
            days_of_stock_remaining,
            reorder_cost_estimate,
            stock_status,
            @AsOf AS report_date
        FROM InventoryStatus
        WHERE
            (@AlertOnly = 0)
            OR (stock_status IN ('Out of Stock', 'Critical — Reorder Now', 'Low Stock — Watch'))
        ORDER BY alert_priority;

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
-- USAGE EXAMPLES
-- All products:      EXEC dbo.sp_inventory_alert @AlertOnly = 0;
-- Alerts only:       EXEC dbo.sp_inventory_alert @AlertOnly = 1;
-- Custom lookback:   EXEC dbo.sp_inventory_alert @LookbackDays = 60, @AlertOnly = 1;
-- =============================================
