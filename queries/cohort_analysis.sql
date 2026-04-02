-- Cohort Analysis: Customer Retention (with Window Function)

WITH customer_cohorts AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', signup_date) AS cohort_month
    FROM customers
),

customer_activity AS (
    SELECT
        c.customer_id,
        cc.cohort_month,
        MIN(DATE_TRUNC('month', o.order_date)) AS first_purchase_month
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN customer_cohorts cc
        ON c.customer_id = cc.customer_id
    GROUP BY c.customer_id, cc.cohort_month
),

retention_calc AS (
    SELECT
        cohort_month,
        customer_id,
        CASE
            WHEN first_purchase_month <= cohort_month + INTERVAL '30 days'
            THEN 1 ELSE 0
        END AS retained_30,
        CASE
            WHEN first_purchase_month <= cohort_month + INTERVAL '60 days'
            THEN 1 ELSE 0
        END AS retained_60,
        CASE
            WHEN first_purchase_month <= cohort_month + INTERVAL '90 days'
            THEN 1 ELSE 0
        END AS retained_90
    FROM customer_activity
)

SELECT DISTINCT
    cohort_month,

    COUNT(customer_id) OVER (PARTITION BY cohort_month) AS cohort_size,

    AVG(retained_30) OVER (PARTITION BY cohort_month) AS retention_30,
    AVG(retained_60) OVER (PARTITION BY cohort_month) AS retention_60,
    AVG(retained_90) OVER (PARTITION BY cohort_month) AS retention_90

FROM retention_calc
ORDER BY cohort_month;