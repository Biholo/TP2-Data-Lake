#!/usr/bin/env bash
# Q15 : exécute Q5-Q8 (OLTP) et Q9-Q14 (Star), mesure les temps.
set -euo pipefail
cd "$(dirname "$0")/.."

OUT=./data/benchmark_results.txt
: > "$OUT"

run () {
  local label="$1" file="$2"
  echo "### $label" | tee -a "$OUT"
  docker exec -i -e PGPASSWORD=retail_pass tp2-postgres psql -U retail_user -d retail \
    < "$file" 2>&1 | tee -a "$OUT"
  echo | tee -a "$OUT"
}

run "Q5 (OLTP) CA par pays"                ./sql/oltp_queries/q5_revenue_by_country.sql
run "Q9 (Star) CA par pays"                ./sql/star_queries/q9_revenue_by_country.sql

run "Q6 (OLTP) CA mensuel par catégorie"   ./sql/oltp_queries/q6_revenue_by_category_month.sql
run "Q9 (Star) CA mensuel par catégorie"   ./sql/star_queries/q9_revenue_by_category_month.sql

run "Q7 (OLTP) Top 50 produits"            ./sql/oltp_queries/q7_top50_products.sql
run "Q9 (Star) Top 50 produits"            ./sql/star_queries/q9_top50_products.sql

run "Q8 (OLTP) Panier moyen fidélité"      ./sql/oltp_queries/q8_avg_basket_loyalty.sql
run "Q9 (Star) Panier moyen fidélité"      ./sql/star_queries/q9_avg_basket_loyalty.sql

run "Q10 (Star) CA mensuel (DATE_TRUNC)"   ./sql/star_queries/q10_monthly_revenue.sql
run "Q11 (Star) Moyenne mobile 30j"        ./sql/star_queries/q11_moving_avg_30d.sql
run "Q12 (Star) RANK() magasins"           ./sql/star_queries/q12_rank_stores.sql
run "Q13 (Star) Top 10 croissance (LAG)"   ./sql/star_queries/q13_top10_growth_products.sql
run "Q14 (Star) CA cumulé (SUM OVER)"      ./sql/star_queries/q14_cumulative_daily_revenue.sql

echo "Résultats complets dans $OUT"
