-- Q9 (Star) : CA mensuel par catégorie (fact_sales JOIN dim_products JOIN dim_date).
\timing on
SELECT
    dp.category,
    DATE_TRUNC('month', dd.full_date) AS month,
    SUM(f.revenue) AS revenue
FROM fact_sales f
JOIN dim_products dp ON f.product_id = dp.product_id
JOIN dim_date dd ON f.date_id = dd.date_id
GROUP BY dp.category, month
ORDER BY dp.category, month;
