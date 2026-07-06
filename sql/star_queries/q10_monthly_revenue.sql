-- Q10 : CA mensuel (GROUP BY + DATE_TRUNC).
\timing on
SELECT
    DATE_TRUNC('month', dd.full_date) AS month,
    SUM(f.revenue) AS revenue
FROM fact_sales f
JOIN dim_date dd ON f.date_id = dd.date_id
GROUP BY month
ORDER BY month;
