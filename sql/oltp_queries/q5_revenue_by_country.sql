-- Q5 (OLTP) : CA total par pays (sales JOIN customers).
\timing on
SELECT c.country, SUM(s.quantity * s.unit_price - s.discount) AS revenue
FROM sales s
JOIN customers c ON s.customer_id = c.customer_id
GROUP BY c.country
ORDER BY revenue DESC;
