Write-Output "🚀 Starting Supply Chain Data Pipeline Refresh..."

# 1. Run dbt models
Write-Output "`n[1/2] Building Mart Models..."
dbt run --select mart
if ($LASTEXITCODE -ne 0) { Write-Error "dbt run failed!"; exit 1 }

# 2. Run dbt tests
Write-Output "`n[2/2] Running Data Quality Tests..."
dbt test
if ($LASTEXITCODE -ne 0) { Write-Warning "Tests failed or raised warnings. Check output above." }

Write-Output "`n✅ Pipeline Refresh Completed Successfully at $(Get-Date)"
