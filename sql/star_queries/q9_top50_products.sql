-- Q9 (Star) : Top 50 produits les plus rentables.
\timing on
SELECT
    dp.product_id,
    dp.product_name,
    SUM(f.revenue) AS revenue
FROM fact_sales f
JOIN dim_products dp ON f.product_id = dp.product_id
GROUP BY dp.product_id, dp.product_name
ORDER BY revenue DESC
LIMIT 50;
