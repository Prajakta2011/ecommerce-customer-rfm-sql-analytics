-- ==============================================================================
-- E-COMMERCE CUSTOMER BEHAVIOR & RFM SEGMENTATION ANALYTICS
-- Database: PostgreSQL / MySQL / AWS Athena
-- Author: Prajakta Pandurang Masal
-- ==============================================================================

-- 1. Table Schema DDL
CREATE TABLE IF NOT EXISTS customer_transactions (
    transaction_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50) NOT NULL,
    transaction_date TIMESTAMP NOT NULL,
    order_amount NUMERIC(12, 2) NOT NULL,
    payment_method VARCHAR(30),
    product_category VARCHAR(50),
    country VARCHAR(50)
);

CREATE INDEX idx_cust_trans_date ON customer_transactions(customer_id, transaction_date);

-- 2. RFM Metrics Calculation using CTEs & Window Functions
WITH rfm_raw AS (
    SELECT
        customer_id,
        MAX(transaction_date) AS last_purchase_date,
        COUNT(transaction_id) AS total_orders,
        SUM(order_amount) AS total_monetary_value,
        AVG(order_amount) AS avg_order_value,
        -- Calculate Recency in days relative to snapshot date
        EXTRACT(DAY FROM ('2024-12-31 23:59:59'::TIMESTAMP - MAX(transaction_date))) AS recency_days
    FROM customer_transactions
    WHERE transaction_date <= '2024-12-31 23:59:59'
    GROUP BY customer_id
),

-- 3. NTILE Scoring (1 to 5 scale)
rfm_scores AS (
    SELECT
        customer_id,
        recency_days,
        total_orders AS frequency,
        total_monetary_value AS monetary,
        avg_order_value,
        -- Lower recency is better (higher score)
        NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,
        -- Higher frequency & monetary is better
        NTILE(5) OVER (ORDER BY total_orders ASC) AS f_score,
        NTILE(5) OVER (ORDER BY total_monetary_value ASC) AS m_score
    FROM rfm_raw
),

-- 4. Customer Behavioral Segmentation Rules
rfm_segments AS (
    SELECT
        customer_id,
        recency_days,
        frequency,
        monetary,
        avg_order_value,
        r_score,
        f_score,
        m_score,
        (r_score * 100 + f_score * 10 + m_score) AS rfm_combined_score,
        CASE
            WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
            WHEN r_score >= 3 AND f_score >= 3 AND m_score >= 3 THEN 'Loyal Customers'
            WHEN r_score >= 4 AND f_score <= 2 THEN 'New / Recent Customers'
            WHEN r_score >= 3 AND f_score <= 3 AND m_score >= 3 THEN 'Potential Loyalists'
            WHEN r_score <= 2 AND f_score >= 3 AND m_score >= 3 THEN 'At Risk (High Value)'
            WHEN r_score <= 2 AND f_score >= 2 THEN 'Need Attention'
            WHEN r_score <= 2 AND f_score <= 2 AND m_score <= 2 THEN 'Hibernating / Churned'
            ELSE 'Promising / General'
        END AS customer_segment
    FROM rfm_scores
)

-- 5. Executive Segment Summary View
SELECT
    customer_segment,
    COUNT(customer_id) AS total_customers,
    ROUND(AVG(recency_days), 1) AS avg_recency_days,
    ROUND(AVG(frequency), 1) AS avg_orders_per_customer,
    ROUND(AVG(monetary), 2) AS avg_monetary_value,
    ROUND(SUM(monetary), 2) AS segment_revenue,
    ROUND((SUM(monetary) * 100.0 / (SELECT SUM(total_monetary_value) FROM rfm_raw)), 2) AS revenue_share_pct
FROM rfm_segments
GROUP BY customer_segment
ORDER BY segment_revenue DESC;
