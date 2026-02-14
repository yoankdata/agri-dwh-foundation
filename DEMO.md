# Demo Runbook

## Launch
```powershell
.\demo.ps1
```

## Checkpoints

1.  **Architecture layers**
    ```sql
    \dt raw.*
    \dt stg.*
    \dt mart.*
    ```

2.  **Data Quality**
    `dbt test` -> **PASS**

3.  **Business Value**
    KPI: **Top régions par revenu**

## Feature Highlight
**Idempotence**: dédup sale_id + incremental
