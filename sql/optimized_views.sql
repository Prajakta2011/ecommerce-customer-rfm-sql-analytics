-- ==============================================================================
-- DATABASE OPTIMIZATIONS, MATERIALIZED VIEWS & AUTOMATED RFM REFRESH
-- Author: Prajakta Pandurang Masal
-- ==============================================================================

-- 1. Indexing Strategies for Sub-Second Query Execution
CREATE INDEX IF NOT EXISTS idx_txn_date ON customer_transactions(transaction_date);
CREATE INDEX IF NOT EXISTS idx_txn_cust_amt ON customer_transactions(customer_id, order_amount);

-- 2. Materialized View for Real-Time Executive Reporting
CREATE MATERIALIZED VIEW IF NOT EXISTS mv_customer_rfm_summary AS
WITH rfm_calc AS (
    SELECT
        customer_id,
        MAX(transaction_date) AS last_purchase_date,
        COUNT(transaction_id) AS total_orders,
        SUM(order_amount) AS total_spend,
        AVG(order_amount) AS avg_order_value,
        EXTRACT(DAY FROM (NOW() - MAX(transaction_date))) AS recency_days
    FROM customer_transactions
    GROUP BY customer_id
),
scored AS (
    SELECT
        customer_id,
        recency_days,
        total_orders,
        total_spend,
        avg_order_value,
        NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,
        NTILE(5) OVER (ORDER BY total_orders ASC) AS f_score,
        NTILE(5) OVER (ORDER BY total_spend ASC) AS m_score
    FROM rfm_calc
)
SELECT
    customer_id,
    recency_days,
    total_orders,
    ROUND(total_spend, 2) AS total_spend,
    ROUND(avg_order_value, 2) AS avg_order_value,
    r_score,
    f_score,
    m_score,
    (r_score * 100 + f_score * 10 + m_score) AS rfm_score,
    CASE
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
        WHEN r_score >= 3 AND f_score >= 3 AND m_score >= 3 THEN 'Loyal Customers'
        WHEN r_score >= 4 AND f_score <= 2 THEN 'New / Recent Customers'
        WHEN r_score >= 3 AND f_score <= 3 AND m_score >= 3 THEN 'Potential Loyalists'
        WHEN r_score <= 2 AND f_score >= 3 AND m_score >= 3 THEN 'At Risk (High Value)'
        WHEN r_score <= 2 AND f_score >= 2 THEN 'Need Attention'
        WHEN r_score <= 2 AND f_score <= 2 AND m_score <= 2 THEN 'Hibernating / Churned'
        ELSE 'Promising / General'
    END AS segment_label
FROM scored;

-- Unique index on materialized view for concurrent refresh
CREATE UNIQUE INDEX IF NOT EXISTS idx_mv_cust_id ON mv_customer_rfm_summary(customer_id);

-- 3. Stored Procedure for Automated Scheduled RFM Refreshes
CREATE OR REPLACE PROCEDURE sp_refresh_rfm_analytics()
LANGUAGE plpgsql
AS $$
BEGIN
    REFRESH MATERIALIZED VIEW CONCURRENTLY mv_customer_rfm_summary;
    RAISE NOTICE 'Customer RFM Materialized View successfully refreshed at %', NOW();
END;
$$;
