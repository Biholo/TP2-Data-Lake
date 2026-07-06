-- Q12 : Classement des magasins par CA (RANK()).
\timing on
SELECT
    store_id,
    SUM(revenue) AS total_revenue,
    RANK() OVER (ORDER BY SUM(revenue) DESC) AS rank
FROM fact_sales
GROUP BY store_id
ORDER BY rank;
