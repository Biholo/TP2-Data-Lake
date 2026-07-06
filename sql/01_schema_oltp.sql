-- Schéma OLTP normalisé : intégrité référentielle stricte (PK + FK).

DROP TABLE IF EXISTS payments CASCADE;
DROP TABLE IF EXISTS sales CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS customers CASCADE;
DROP TABLE IF EXISTS stores CASCADE;

CREATE TABLE customers (
    customer_id   INTEGER PRIMARY KEY,
    first_name    TEXT        NOT NULL,
    last_name     TEXT        NOT NULL,
    email         TEXT        NOT NULL,
    country       TEXT        NOT NULL,
    loyalty_level TEXT        NOT NULL CHECK (loyalty_level IN ('Bronze','Silver','Gold','Platinum')),
    signup_date   DATE        NOT NULL
);

CREATE TABLE products (
    product_id    INTEGER PRIMARY KEY,
    product_name  TEXT        NOT NULL,
    category      TEXT        NOT NULL,
    brand         TEXT        NOT NULL,
    list_price    NUMERIC(10,2) NOT NULL
);

CREATE TABLE stores (
    store_id      SMALLINT PRIMARY KEY,
    store_name    TEXT        NOT NULL,
    country       TEXT        NOT NULL,
    city          TEXT        NOT NULL,
    opened_date   DATE        NOT NULL
);

CREATE TABLE sales (
    sale_id      BIGINT PRIMARY KEY,
    sale_date    TIMESTAMP     NOT NULL,
    customer_id  INTEGER       NOT NULL REFERENCES customers(customer_id),
    product_id   INTEGER       NOT NULL REFERENCES products(product_id),
    store_id     SMALLINT      NOT NULL REFERENCES stores(store_id),
    quantity     SMALLINT      NOT NULL,
    unit_price   NUMERIC(10,2) NOT NULL,
    discount     NUMERIC(5,2)  NOT NULL DEFAULT 0
);

CREATE TABLE payments (
    payment_id     BIGINT PRIMARY KEY,
    sale_id        BIGINT        NOT NULL UNIQUE REFERENCES sales(sale_id),
    payment_method TEXT          NOT NULL CHECK (payment_method IN ('card','cash','mobile','voucher')),
    amount         NUMERIC(10,2) NOT NULL,
    payment_date   TIMESTAMP     NOT NULL,
    status         TEXT          NOT NULL DEFAULT 'completed'
);
