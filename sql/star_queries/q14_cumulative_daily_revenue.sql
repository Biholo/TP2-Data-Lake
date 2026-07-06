-- Q14 : CA cumulé par jour (SUM() OVER()).
\timing on
WITH daily AS (
    SELECT dd.full_date AS day, SUM(f.revenue) AS revenue
    FROM fact_sales f
    JOIN dim_date dd ON f.date_id = dd.date_id
    GROUP BY dd.full_date
)
SELECT
    day,
    revenue,
    SUM(revenue) OVER (ORDER BY day) AS cumulative_revenue
FROM daily
ORDER BY day;
