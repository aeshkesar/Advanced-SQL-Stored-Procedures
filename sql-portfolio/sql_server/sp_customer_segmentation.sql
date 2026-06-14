-- =============================================
-- Stored Procedure : sp_customer_segmentation
-- Author           : Aeshita Kesarwani
-- Created          : June 2026
-- Description      : RFM (Recency, Frequency, Monetary) segmentation.
--                    Scores each customer 1–4 on each dimension,
--                    then maps them to business segments.
-- Parameters       : @AnalysisDate DATE (defaults to today)
-- =============================================

USE SalesDB;
GO

IF OBJECT_ID('dbo.sp_customer_segmentation', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_customer_segmentation;
GO

CREATE PROCEDURE dbo.sp_customer_segmentation
    @AnalysisDate DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- Default to today if not supplied
    IF @AnalysisDate IS NULL
        SET @AnalysisDate = CAST(GETDATE() AS DATE);

    BEGIN TRY

        -- Step 1: Raw RFM metrics per customer
        IF OBJECT_ID('tempdb..#rfm_raw') IS NOT NULL DROP TABLE #rfm_raw;

        SELECT
            c.customer_id,
            c.customer_name,
            c.email,
            c.city,
            c.segment                                               AS original_segment,
            MAX(o.order_date)                                       AS last_order_date,
            DATEDIFF(DAY, MAX(o.order_date), @AnalysisDate)        AS recency_days,
            COUNT(DISTINCT o.order_id)                              AS frequency,
            ROUND(SUM(oi.quantity * oi.unit_price), 2)             AS monetary_value
        INTO #rfm_raw
        FROM dbo.customers c
        INNER JOIN dbo.orders o
            ON c.customer_id = o.customer_id
           AND o.status != 'Cancelled'
        INNER JOIN dbo.order_items oi
            ON o.order_id = oi.order_id
        GROUP BY
            c.customer_id, c.customer_name, c.email,
            c.city, c.segment;

        -- Step 2: Score 1–4 using NTILE (4 = best)
        IF OBJECT_ID('tempdb..#rfm_scored') IS NOT NULL DROP TABLE #rfm_scored;

        SELECT
            customer_id,
            customer_name,
            email,
            city,
            original_segment,
            last_order_date,
            recency_days,
            frequency,
            monetary_value,
            -- Lower recency_days = more recent = higher score
            5 - NTILE(4) OVER (ORDER BY recency_days ASC)   AS r_score,
            NTILE(4)     OVER (ORDER BY frequency ASC)       AS f_score,
            NTILE(4)     OVER (ORDER BY monetary_value ASC)  AS m_score
        INTO #rfm_scored
        FROM #rfm_raw;

        -- Step 3: Composite score and segment label
        SELECT
            customer_id,
            customer_name,
            email,
            city,
            last_order_date,
            recency_days,
            frequency,
            monetary_value,
            r_score,
            f_score,
            m_score,
            (r_score + f_score + m_score)        AS rfm_total_score,
            CASE
                WHEN r_score = 4 AND f_score = 4 AND m_score = 4
                    THEN 'Champions'
                WHEN r_score >= 3 AND f_score >= 3
                    THEN 'Loyal Customers'
                WHEN r_score = 4 AND f_score <= 2
                    THEN 'Recent Customers'
                WHEN r_score >= 3 AND m_score >= 3
                    THEN 'Potential Loyalists'
                WHEN r_score = 2 AND f_score >= 2
                    THEN 'At Risk'
                WHEN r_score = 1 AND f_score >= 3
                    THEN 'Cannot Lose Them'
                WHEN r_score <= 2 AND f_score <= 2 AND m_score <= 2
                    THEN 'Hibernating'
                ELSE 'Need Attention'
            END                                   AS rfm_segment,
            -- Rank within each segment by monetary value
            ROW_NUMBER() OVER (
                PARTITION BY
                    CASE
                        WHEN r_score = 4 AND f_score = 4 AND m_score = 4 THEN 'Champions'
                        WHEN r_score >= 3 AND f_score >= 3               THEN 'Loyal Customers'
                        WHEN r_score = 4 AND f_score <= 2                THEN 'Recent Customers'
                        WHEN r_score >= 3 AND m_score >= 3               THEN 'Potential Loyalists'
                        WHEN r_score = 2 AND f_score >= 2                THEN 'At Risk'
                        WHEN r_score = 1 AND f_score >= 3                THEN 'Cannot Lose Them'
                        WHEN r_score <= 2 AND f_score <= 2 AND m_score <= 2 THEN 'Hibernating'
                        ELSE 'Need Attention'
                    END
                ORDER BY monetary_value DESC
            )                                     AS rank_in_segment
        FROM #rfm_scored
        ORDER BY rfm_total_score DESC, monetary_value DESC;

        -- Cleanup
        DROP TABLE #rfm_raw;
        DROP TABLE #rfm_scored;

    END TRY
    BEGIN CATCH
        IF OBJECT_ID('tempdb..#rfm_raw')    IS NOT NULL DROP TABLE #rfm_raw;
        IF OBJECT_ID('tempdb..#rfm_scored') IS NOT NULL DROP TABLE #rfm_scored;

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
-- EXEC dbo.sp_customer_segmentation;
-- EXEC dbo.sp_customer_segmentation @AnalysisDate = '2024-12-31';
-- =============================================
