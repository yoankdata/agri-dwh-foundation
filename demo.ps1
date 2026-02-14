# demo.ps1
Write-Host "🚀 Starting Agri DWH Demo..." -ForegroundColor Green

Write-Host "1️⃣ Starting Database..." -ForegroundColor Cyan
docker compose up -d

Write-Host "2️⃣ Generating Synthetic Data..." -ForegroundColor Cyan
python generate_agri_dataset.py

Write-Host "3️⃣ Running dbt Pipeline..." -ForegroundColor Cyan
dbt deps
dbt seed --full-refresh
dbt run --full-refresh
dbt test --select marts
dbt docs generate

Write-Host "✅ Demo complete. KPI sample (Top Regions by Revenue):" -ForegroundColor Green
docker exec -it agri_dwh_pg psql -U agri -d agri_dwh -c "select f.region, sum(s.revenue_fcfa) as revenue_fcfa from mart.fact_sales s join mart.dim_farm f using (farm_id) group by 1 order by 2 desc limit 10;"
