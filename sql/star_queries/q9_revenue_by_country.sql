-- Q9 (Star) : CA total par pays (fact_sales JOIN dim_customers).
\timing on
SELECT dc.country, SUM(f.revenue) AS revenue
FROM fact_sales f
JOIN dim_customers dc ON f.customer_id = dc.customer_id
GROUP BY dc.country
ORDER BY revenue DESC;
