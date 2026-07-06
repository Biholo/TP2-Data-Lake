-- Q11 : Moyenne mobile sur 30 jours du CA journalier (Window Function).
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
    AVG(revenue) OVER (ORDER BY day ROWS BETWEEN 29 PRECEDING AND CURRENT ROW) AS moving_avg_30d
FROM daily
ORDER BY day;
