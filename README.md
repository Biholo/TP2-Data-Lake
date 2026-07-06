# TP2 — De l'OLTP à l'OLAP dans PostgreSQL (schéma en étoile)

Un seul moteur (`PostgreSQL 17`, full Docker) : schéma OLTP normalisé + schéma en étoile
dans la même base `retail`, pour comparer les deux modèles à moteur égal.

## Arborescence

```
tp2/
├── docker-compose.yml
├── sql/
│   ├── 01_schema_oltp.sql       # customers, products, stores, sales, payments (PK/FK)
│   ├── 02_indexes_oltp.sql      # index sur les FK, après chargement
│   ├── 03_populate_payments.sql # payments dérivé de sales (set-based)
│   ├── 04_schema_star.sql       # dim_customers, dim_products, dim_stores, dim_date, fact_sales
│   ├── 05_populate_star.sql     # ETL OLTP -> étoile
│   ├── 06_indexes_star.sql      # index sur les FK du fact
│   ├── oltp_queries/            # Q5-Q8 (jointures lourdes)
│   └── star_queries/            # Q9 (mêmes 4 requêtes) + Q10-Q14 (window functions)
├── scripts/
│   ├── requirements.txt
│   ├── generate_data.py         # Q2 : génère + insère customers/products/stores/sales (COPY vectorisé)
│   └── run_benchmarks.sh        # Q15 : exécute Q5-Q14, mesure les temps
└── data/                        # résultats de benchmark
```

## 1-2. Lancer la stack + créer le schéma OLTP + générer les données

```bash
cd tp2
docker compose up -d
docker compose ps   # attendre healthy

python -m venv .venv && source .venv/Scripts/activate   # .venv/bin/activate sous Linux/Mac
pip install -r scripts/requirements.txt

python scripts/generate_data.py
# --customers 2000000 --products 150000 --stores 250 --sales 50000000 par défaut
```

Le script : crée le schéma (`01_schema_oltp.sql`), génère customers/products/stores/sales
en batches via `numpy`/`pandas` + `COPY FROM STDIN` (row-by-row `INSERT` serait beaucoup
trop lent sur 50M lignes), pose les index (`02_indexes_oltp.sql`), puis dérive `payments`
en SQL set-based (`03_populate_payments.sql`, 1 paiement par vente).

Test rapide avec un petit volume avant le run complet :
```bash
python scripts/generate_data.py --customers 2000 --products 500 --stores 10 --sales 20000
```

## 3. Schéma en étoile

```bash
docker exec -i -e PGPASSWORD=retail_pass tp2-postgres psql -U retail_user -d retail < sql/04_schema_star.sql
docker exec -i -e PGPASSWORD=retail_pass tp2-postgres psql -U retail_user -d retail < sql/05_populate_star.sql
docker exec -i -e PGPASSWORD=retail_pass tp2-postgres psql -U retail_user -d retail < sql/06_indexes_star.sql
```

`fact_sales` porte un `revenue` précalculé (`quantity*unit_price-discount`) — pas besoin de
recalculer l'expression à chaque requête. `dim_date` couvre tout le calendrier 2020-2025
en une fois (`generate_series`), pas seulement les dates avec ventes.

## 4. Pourquoi accepte-t-on la duplication en OLAP ?

Le modèle en étoile duplique volontairement des attributs (ex : `country` répété dans
chaque ligne de `dim_customers`, `revenue` précalculé dans `fact_sales`) :

- **Lecture >> écriture.** L'OLAP est alimenté par batch (ETL) et lu massivement par des
  analystes. Le coût de mise à jour (anomalies de duplication) qui justifie la 3NF en OLTP
  ne s'applique presque plus : il n'y a pas d'écriture concurrente à protéger.
- **Moins de jointures = scans plus rapides.** Dénormaliser évite de retraverser 3-4 tables
  normalisées pour un agrégat simple ; en écriture colonne (type ClickHouse, TP1) ce gain est
  encore plus net, mais même en row-store Postgres, moins de jointures = moins de random I/O.
- **Le schéma en étoile fige un contrat de lecture stable** (grain de la table de faits,
  dimensions), pensé pour des requêtes d'agrégation répétées, pas pour des transactions
  ponctuelles nécessitant la cohérence stricte qu'apporte la normalisation.
- La cohérence est déplacée de la base vers le pipeline ETL : c'est lui qui garantit que
  les dimensions dénormalisées restent synchronisées avec la source OLTP.

## 5-8. Requêtes OLTP (jointures lourdes) vs 9. Requêtes Star (mêmes 4 + Q10-14)

```bash
bash scripts/run_benchmarks.sh
```

Résultats dans `data/benchmark_results.txt`.

| # | OLTP (sales+customers/products) | Star (fact_sales+dims) |
|---|---|---|
| CA par pays | `sql/oltp_queries/q5_revenue_by_country.sql` | `sql/star_queries/q9_revenue_by_country.sql` |
| CA mensuel par catégorie | `sql/oltp_queries/q6_revenue_by_category_month.sql` | `sql/star_queries/q9_revenue_by_category_month.sql` |
| Top 50 produits | `sql/oltp_queries/q7_top50_products.sql` | `sql/star_queries/q9_top50_products.sql` |
| Panier moyen / fidélité | `sql/oltp_queries/q8_avg_basket_loyalty.sql` | `sql/star_queries/q9_avg_basket_loyalty.sql` |

**Pourquoi la version étoile est plus rapide, à moteur Postgres identique :**
- `revenue` est précalculé dans `fact_sales` → pas de recalcul de l'expression
  `quantity*unit_price-discount` sur 50M lignes à chaque requête.
- Les dimensions (`dim_products`, `dim_customers`) ne portent que les colonnes utiles à
  l'analyse (pas d'email, pas de `signup_date`...) → lignes plus étroites, plus de tuples
  par page, moins d'I/O par jointure.
- Le grain de `fact_sales` est fixe et documenté : le planner Postgres bénéficie de
  statistiques plus prévisibles sur un schéma pensé pour l'agrégation.
- Le gain reste modeste comparé à un vrai moteur colonne (ClickHouse, TP1) : Postgres reste
  row-store des deux côtés. Le schéma en étoile optimise le *modèle logique* ; passer à un
  moteur OLAP optimise en plus le *stockage physique*.

## 10-14. Window functions sur le schéma en étoile

| # | Requête | Fichier |
|---|---|---|
| 10 | CA mensuel (GROUP BY + DATE_TRUNC) | `sql/star_queries/q10_monthly_revenue.sql` |
| 11 | Moyenne mobile 30 jours | `sql/star_queries/q11_moving_avg_30d.sql` |
| 12 | Classement magasins (RANK()) | `sql/star_queries/q12_rank_stores.sql` |
| 13 | Top 10 croissance mensuelle (LAG()) | `sql/star_queries/q13_top10_growth_products.sql` |
| 14 | CA cumulé par jour (SUM() OVER()) | `sql/star_queries/q14_cumulative_daily_revenue.sql` |

## 15. Benchmark de performance

`scripts/run_benchmarks.sh` exécute Q5-Q14 avec `\timing on` et écrit tout dans
`data/benchmark_results.txt` (temps `psql` par requête, comparaison directe OLTP vs Star
pour Q5-Q8/Q9).
