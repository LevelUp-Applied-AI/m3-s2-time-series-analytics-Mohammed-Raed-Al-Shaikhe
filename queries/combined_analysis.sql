-- Combined Analysis: Revenue, Growth & Trend

WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', o.order_date) AS month,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY month
)

SELECT
    month,
    revenue,

    -- Growth
    LAG(revenue) OVER (ORDER BY month) AS previous_month_revenue,
    (revenue - LAG(revenue) OVER (ORDER BY month)) AS growth_amount,
    (revenue - LAG(revenue) OVER (ORDER BY month)) /
        LAG(revenue) OVER (ORDER BY month) AS growth_rate,

    -- Trend
    AVG(revenue) OVER (
        ORDER BY month
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS moving_avg_3m

FROM monthly_revenue
ORDER BY month;