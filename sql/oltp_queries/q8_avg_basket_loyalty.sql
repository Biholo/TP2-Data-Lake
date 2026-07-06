-- Q8 (OLTP) : Panier moyen par niveau de fidélité (sales JOIN customers).
\timing on
SELECT
    c.loyalty_level,
    AVG(s.quantity * s.unit_price - s.discount) AS avg_basket,
    COUNT(*) AS nb_sales
FROM sales s
JOIN customers c ON s.customer_id = c.customer_id
GROUP BY c.loyalty_level
ORDER BY avg_basket DESC;
