-- Index créés après le chargement en masse (join/filter côté OLTP).
CREATE INDEX IF NOT EXISTS idx_sales_customer  ON sales (customer_id);
CREATE INDEX IF NOT EXISTS idx_sales_product   ON sales (product_id);
CREATE INDEX IF NOT EXISTS idx_sales_store     ON sales (store_id);
CREATE INDEX IF NOT EXISTS idx_sales_date      ON sales (sale_date);
CREATE INDEX IF NOT EXISTS idx_payments_sale   ON payments (sale_id);

ANALYZE customers;
ANALYZE products;
ANALYZE stores;
ANALYZE sales;
ANALYZE payments;
