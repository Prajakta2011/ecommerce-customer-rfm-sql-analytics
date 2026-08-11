-- ==============================================================================
-- COHORT RETENTION & MONTH-OVER-MONTH REVENUE RETENTION ANALYSIS
-- Author: Prajakta Pandurang Masal
-- ==============================================================================

-- 1. Identify User First Purchase Cohort (Acquisition Month)
WITH user_first_purchase AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', MIN(transaction_date)) AS cohort_month
    FROM customer_transactions
    GROUP BY customer_id
),

-- 2. Map all subsequent transactions to respective Cohort Index (Month 0, Month 1, Month 2...)
user_activities AS (
    SELECT
        t.customer_id,
        u.cohort_month,
        DATE_TRUNC('month', t.transaction_date) AS activity_month,
        (
            EXTRACT(YEAR FROM DATE_TRUNC('month', t.transaction_date)) * 12 +
            EXTRACT(MONTH FROM DATE_TRUNC('month', t.transaction_date))
        ) - (
            EXTRACT(YEAR FROM u.cohort_month) * 12 +
            EXTRACT(MONTH FROM u.cohort_month)
        ) AS cohort_index,
        t.order_amount
    FROM customer_transactions t
    JOIN user_first_purchase u ON t.customer_id = u.customer_id
),

-- 3. Aggregate Monthly Cohort User Retention & Retained Revenue
cohort_retention_summary AS (
    SELECT
        TO_CHAR(cohort_month, 'YYYY-MM') AS cohort_cohort,
        cohort_index,
        COUNT(DISTINCT customer_id) AS active_customers,
        ROUND(SUM(order_amount), 2) AS total_cohort_revenue
    FROM user_activities
    GROUP BY cohort_month, cohort_index
)

-- 4. Calculate Retention Rate (%) relative to Month 0 base
SELECT
    c.cohort_cohort,
    c.cohort_index,
    c.active_customers,
    c.total_cohort_revenue,
    FIRST_VALUE(c.active_customers) OVER (
        PARTITION BY c.cohort_cohort ORDER BY c.cohort_index
    ) AS initial_cohort_size,
    ROUND(
        (c.active_customers * 100.0 / FIRST_VALUE(c.active_customers) OVER (
            PARTITION BY c.cohort_cohort ORDER BY c.cohort_index
        )), 2
    ) AS retention_rate_pct
FROM cohort_retention_summary c
ORDER BY c.cohort_cohort, c.cohort_index;
