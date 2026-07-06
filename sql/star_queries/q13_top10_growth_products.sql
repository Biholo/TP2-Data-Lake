-- Q13 : Top 10 produits à plus forte croissance mensuelle (LAG()).
\timing on
WITH monthly AS (
    SELECT
        f.product_id,
        DATE_TRUNC('month', dd.full_date) AS month,
        SUM(f.revenue) AS revenue
    FROM fact_sales f
    JOIN dim_date dd ON f.date_id = dd.date_id
    GROUP BY f.product_id, month
),
growth AS (
    SELECT
        product_id,
        month,
        revenue,
        LAG(revenue) OVER (PARTITION BY product_id ORDER BY month) AS prev_revenue
    FROM monthly
)
SELECT
    product_id,
    month,
    revenue,
    prev_revenue,
    ROUND((revenue - prev_revenue) / NULLIF(prev_revenue, 0) * 100, 2) AS growth_pct
FROM growth
WHERE prev_revenue IS NOT NULL
ORDER BY growth_pct DESC
LIMIT 10;
