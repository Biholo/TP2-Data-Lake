"""TP2 - Q1/Q2 : crée le schéma OLTP et génère+insère les données via COPY (bulk, vectorisé numpy/pandas).

Génère : customers, products, stores, sales (payments dérivé ensuite en SQL set-based).
Row-by-row INSERT serait beaucoup trop lent pour 50M lignes -> génération vectorisée + COPY FROM STDIN.
"""
import argparse
import io
import pathlib
import time

import numpy as np
import pandas as pd
import psycopg2

HERE = pathlib.Path(__file__).resolve().parent
SQL_DIR = HERE.parent / "sql"

FIRST_NAMES = [
    "Jean", "Marie", "Pierre", "Sophie", "Luc", "Claire", "Nicolas", "Julie",
    "Thomas", "Camille", "Alexandre", "Emma", "Antoine", "Laura", "Julien",
    "Sarah", "Mathieu", "Chloe", "David", "Manon",
]
LAST_NAMES = [
    "Martin", "Bernard", "Dubois", "Thomas", "Robert", "Petit", "Durand",
    "Leroy", "Moreau", "Simon", "Laurent", "Lefebvre", "Michel", "Garcia",
    "Andre", "Lambert", "Bonnet", "Francois", "Girard", "Roux",
]
COUNTRIES = ["France", "Belgique", "Suisse", "Luxembourg", "Allemagne", "Espagne", "Italie"]
COUNTRY_WEIGHTS = [0.55, 0.15, 0.10, 0.05, 0.08, 0.04, 0.03]
LOYALTY_LEVELS = ["Bronze", "Silver", "Gold", "Platinum"]
LOYALTY_WEIGHTS = [0.40, 0.30, 0.20, 0.10]
CATEGORIES = [
    "Alimentaire", "Boissons", "Hygiene", "Electromenager", "Vetements",
    "Jouets", "Sport", "Maison", "Jardin", "High-Tech", "Beaute",
    "Papeterie", "Bricolage", "Automobile", "Epicerie",
]
BRANDS = [f"Brand_{c}" for c in "ABCDEFGHIJKL"]
CITIES = ["Paris", "Lyon", "Marseille", "Bruxelles", "Geneve", "Luxembourg",
          "Berlin", "Madrid", "Milan", "Lille", "Nantes", "Toulouse"]

DB = dict(host="localhost", port=5433, dbname="retail", user="retail_user", password="retail_pass")


def connect():
    conn = psycopg2.connect(**DB)
    conn.autocommit = True
    return conn


def apply_sql(conn, filename):
    sql = (SQL_DIR / filename).read_text(encoding="utf-8")
    with conn.cursor() as cur:
        cur.execute(sql)


def copy_df(conn, df, table, columns):
    buf = io.StringIO()
    df.to_csv(buf, index=False, header=False, columns=columns)
    buf.seek(0)
    with conn.cursor() as cur:
        cur.copy_expert(f"COPY {table} ({', '.join(columns)}) FROM STDIN WITH (FORMAT csv)", buf)


def gen_customers(conn, n, batch_size, seed):
    rng = np.random.default_rng(seed)
    cols = ["customer_id", "first_name", "last_name", "email", "country", "loyalty_level", "signup_date"]
    base_date = np.datetime64("2015-01-01")
    for start in range(1, n + 1, batch_size):
        end = min(start + batch_size - 1, n)
        size = end - start + 1
        ids = np.arange(start, end + 1)
        first = rng.choice(FIRST_NAMES, size=size)
        last = rng.choice(LAST_NAMES, size=size)
        country = rng.choice(COUNTRIES, size=size, p=COUNTRY_WEIGHTS)
        loyalty = rng.choice(LOYALTY_LEVELS, size=size, p=LOYALTY_WEIGHTS)
        signup = base_date + rng.integers(0, 4015, size=size).astype("timedelta64[D]")
        df = pd.DataFrame({
            "customer_id": ids,
            "first_name": first,
            "last_name": last,
            "email": [f"{f.lower()}.{l.lower()}{i}@example.com" for f, l, i in zip(first, last, ids)],
            "country": country,
            "loyalty_level": loyalty,
            "signup_date": signup,
        })
        copy_df(conn, df, "customers", cols)
        print(f"  customers {start}-{end}")


def gen_products(conn, n, batch_size, seed):
    rng = np.random.default_rng(seed)
    cols = ["product_id", "product_name", "category", "brand", "list_price"]
    for start in range(1, n + 1, batch_size):
        end = min(start + batch_size - 1, n)
        size = end - start + 1
        ids = np.arange(start, end + 1)
        category = rng.choice(CATEGORIES, size=size)
        brand = rng.choice(BRANDS, size=size)
        price = np.round(2 + rng.random(size) * 498, 2)
        df = pd.DataFrame({
            "product_id": ids,
            "product_name": [f"Product_{i}" for i in ids],
            "category": category,
            "brand": brand,
            "list_price": price,
        })
        copy_df(conn, df, "products", cols)
        print(f"  products {start}-{end}")


def gen_stores(conn, n, seed):
    rng = np.random.default_rng(seed)
    cols = ["store_id", "store_name", "country", "city", "opened_date"]
    ids = np.arange(1, n + 1)
    country = rng.choice(COUNTRIES, size=n, p=COUNTRY_WEIGHTS)
    city = rng.choice(CITIES, size=n)
    base_date = np.datetime64("2005-01-01")
    opened = base_date + rng.integers(0, 6939, size=n).astype("timedelta64[D]")
    df = pd.DataFrame({
        "store_id": ids,
        "store_name": [f"Store_{i:03d}" for i in ids],
        "country": country,
        "city": city,
        "opened_date": opened,
    })
    copy_df(conn, df, "stores", cols)
    print(f"  stores 1-{n}")


def gen_sales(conn, n, batch_size, n_customers, n_products, n_stores, seed):
    rng = np.random.default_rng(seed)
    cols = ["sale_id", "sale_date", "customer_id", "product_id", "store_id", "quantity", "unit_price", "discount"]
    base_date = np.datetime64("2020-01-01T00:00:00")
    for start in range(1, n + 1, batch_size):
        end = min(start + batch_size - 1, n)
        size = end - start + 1
        ids = np.arange(start, end + 1)
        sale_date = base_date + rng.integers(0, 2191 * 86400, size=size).astype("timedelta64[s]")
        customer_id = rng.integers(1, n_customers + 1, size=size)
        product_id = rng.integers(1, n_products + 1, size=size)
        store_id = rng.integers(1, n_stores + 1, size=size)
        quantity = rng.integers(1, 6, size=size)
        unit_price = np.round(2 + rng.random(size) * 498, 2)
        has_discount = rng.random(size) < 0.25
        discount = np.where(has_discount, np.round(rng.random(size) * 20, 2), 0.0)
        df = pd.DataFrame({
            "sale_id": ids,
            "sale_date": sale_date,
            "customer_id": customer_id,
            "product_id": product_id,
            "store_id": store_id,
            "quantity": quantity,
            "unit_price": unit_price,
            "discount": discount,
        })
        copy_df(conn, df, "sales", cols)
        print(f"  sales {start}-{end}")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--customers", type=int, default=2_000_000)
    parser.add_argument("--products", type=int, default=150_000)
    parser.add_argument("--stores", type=int, default=250)
    parser.add_argument("--sales", type=int, default=50_000_000)
    parser.add_argument("--customer-batch", type=int, default=500_000)
    parser.add_argument("--product-batch", type=int, default=150_000)
    parser.add_argument("--sales-batch", type=int, default=1_000_000)
    parser.add_argument("--skip-schema", action="store_true")
    parser.add_argument("--skip-indexes", action="store_true")
    parser.add_argument("--skip-payments", action="store_true")
    parser.add_argument("--seed", type=int, default=42)
    args = parser.parse_args()

    conn = connect()
    t0 = time.perf_counter()

    if not args.skip_schema:
        print("Schema OLTP...")
        apply_sql(conn, "01_schema_oltp.sql")

    print(f"Customers ({args.customers})...")
    gen_customers(conn, args.customers, args.customer_batch, args.seed)

    print(f"Products ({args.products})...")
    gen_products(conn, args.products, args.product_batch, args.seed + 1)

    print(f"Stores ({args.stores})...")
    gen_stores(conn, args.stores, args.seed + 2)

    print(f"Sales ({args.sales})...")
    gen_sales(conn, args.sales, args.sales_batch, args.customers, args.products, args.stores, args.seed + 3)

    if not args.skip_indexes:
        print("Indexes OLTP...")
        apply_sql(conn, "02_indexes_oltp.sql")

    if not args.skip_payments:
        print("Payments (derive from sales)...")
        apply_sql(conn, "03_populate_payments.sql")

    elapsed = time.perf_counter() - t0
    print(f"Done in {elapsed:.1f}s")
    conn.close()


if __name__ == "__main__":
    main()
