-- Q9 (Star) : Panier moyen par niveau de fidélité.
\timing on
SELECT
    dc.loyalty_level,
    AVG(f.revenue) AS avg_basket,
    COUNT(*) AS nb_sales
FROM fact_sales f
JOIN dim_customers dc ON f.customer_id = dc.customer_id
GROUP BY dc.loyalty_level
ORDER BY avg_basket DESC;
