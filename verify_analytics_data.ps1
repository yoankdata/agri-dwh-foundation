$tables = @("mart.kpi_global", "mart.volatility_analysis", "mart.logistics_margin", "mart.data_quality_metrics")

foreach ($table in $tables) {
    Write-Output "`n=== $table ==="
    docker exec -i agri_dwh_pg psql -U agri -d agri_dwh -c "select * from $table limit 5;"
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Failed to query $table"
    }
}
