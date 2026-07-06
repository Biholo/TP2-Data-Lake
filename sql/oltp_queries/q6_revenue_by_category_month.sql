-- Q6 (OLTP) : CA mensuel par catégorie de produit (sales JOIN products).
\timing on
SELECT
    p.category,
    DATE_TRUNC('month', s.sale_date) AS month,
    SUM(s.quantity * s.unit_price - s.discount) AS revenue
FROM sales s
JOIN products p ON s.product_id = p.product_id
GROUP BY p.category, month
ORDER BY p.category, month;
