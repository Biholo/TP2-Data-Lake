-- Index sur les FK du fact (après chargement).
CREATE INDEX IF NOT EXISTS idx_fact_customer ON fact_sales (customer_id);
CREATE INDEX IF NOT EXISTS idx_fact_product  ON fact_sales (product_id);
CREATE INDEX IF NOT EXISTS idx_fact_store    ON fact_sales (store_id);
CREATE INDEX IF NOT EXISTS idx_fact_date     ON fact_sales (date_id);

ANALYZE dim_date;
ANALYZE dim_customers;
ANALYZE dim_products;
ANALYZE dim_stores;
ANALYZE fact_sales;
