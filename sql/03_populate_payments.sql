-- Payments 1:1 avec sales, dérivé en masse (set-based, pas de boucle Python).
INSERT INTO payments (payment_id, sale_id, payment_method, amount, payment_date, status)
SELECT
    sale_id AS payment_id,
    sale_id,
    (ARRAY['card','cash','mobile','voucher'])[1 + floor(random() * 4)::int] AS payment_method,
    (quantity * unit_price - discount) AS amount,
    sale_date + (floor(random() * 3) || ' minutes')::interval AS payment_date,
    'completed' AS status
FROM sales;
