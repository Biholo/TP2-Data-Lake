-- Schéma en étoile : dimensions dénormalisées + table de faits.

DROP TABLE IF EXISTS fact_sales CASCADE;
DROP TABLE IF EXISTS dim_date CASCADE;
DROP TABLE IF EXISTS dim_stores CASCADE;
DROP TABLE IF EXISTS dim_products CASCADE;
DROP TABLE IF EXISTS dim_customers CASCADE;

CREATE TABLE dim_customers (
    customer_id   INTEGER PRIMARY KEY,
    full_name     TEXT NOT NULL,
    country       TEXT NOT NULL,
    loyalty_level TEXT NOT NULL
);

CREATE TABLE dim_products (
    product_id   INTEGER PRIMARY KEY,
    product_name TEXT NOT NULL,
    category     TEXT NOT NULL,
    brand        TEXT NOT NULL
);

CREATE TABLE dim_stores (
    store_id   SMALLINT PRIMARY KEY,
    store_name TEXT NOT NULL,
    country    TEXT NOT NULL,
    city       TEXT NOT NULL
);

CREATE TABLE dim_date (
    date_id     INTEGER PRIMARY KEY,   -- YYYYMMDD
    full_date   DATE NOT NULL UNIQUE,
    year        SMALLINT NOT NULL,
    quarter     SMALLINT NOT NULL,
    month       SMALLINT NOT NULL,
    day         SMALLINT NOT NULL,
    day_of_week SMALLINT NOT NULL
);

-- Dénormalisation volontaire : revenue précalculé, pas de re-jointure requise pour l'agrégat de base.
CREATE TABLE fact_sales (
    sale_id     BIGINT PRIMARY KEY,
    date_id     INTEGER  NOT NULL REFERENCES dim_date(date_id),
    customer_id INTEGER  NOT NULL REFERENCES dim_customers(customer_id),
    product_id  INTEGER  NOT NULL REFERENCES dim_products(product_id),
    store_id    SMALLINT NOT NULL REFERENCES dim_stores(store_id),
    quantity    SMALLINT NOT NULL,
    unit_price  NUMERIC(10,2) NOT NULL,
    discount    NUMERIC(5,2)  NOT NULL DEFAULT 0,
    revenue     NUMERIC(12,2) NOT NULL
);
