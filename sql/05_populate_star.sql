-- ETL : peuple le schéma en étoile depuis le schéma OLTP (set-based, pas de boucle applicative).

INSERT INTO dim_date (date_id, full_date, year, quarter, month, day, day_of_week)
SELECT
    to_char(d, 'YYYYMMDD')::int,
    d::date,
    EXTRACT(YEAR FROM d)::smallint,
    EXTRACT(QUARTER FROM d)::smallint,
    EXTRACT(MONTH FROM d)::smallint,
    EXTRACT(DAY FROM d)::smallint,
    EXTRACT(ISODOW FROM d)::smallint
FROM generate_series('2020-01-01'::date, '2025-12-31'::date, interval '1 day') AS d;

INSERT INTO dim_customers (customer_id, full_name, country, loyalty_level)
SELECT customer_id, first_name || ' ' || last_name, country, loyalty_level
FROM customers;

INSERT INTO dim_products (product_id, product_name, category, brand)
SELECT product_id, product_name, category, brand
FROM products;

INSERT INTO dim_stores (store_id, store_name, country, city)
SELECT store_id, store_name, country, city
FROM stores;

INSERT INTO fact_sales (sale_id, date_id, customer_id, product_id, store_id, quantity, unit_price, discount, revenue)
SELECT
    sale_id,
    to_char(sale_date::date, 'YYYYMMDD')::int,
    customer_id,
    product_id,
    store_id,
    quantity,
    unit_price,
    discount,
    (quantity * unit_price - discount)
FROM sales;
