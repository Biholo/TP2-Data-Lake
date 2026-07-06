-- Q7 (OLTP) : Top 50 produits les plus rentables.
\timing on
SELECT
    p.product_id,
    p.product_name,
    SUM(s.quantity * s.unit_price - s.discount) AS revenue
FROM sales s
JOIN products p ON s.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY revenue DESC
LIMIT 50;
