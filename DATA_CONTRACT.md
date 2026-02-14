# Data Contract - Fact Sales (Gold)

## Grain
One row per individual sales transaction.
- **Uniqueness**: `sale_id` is the primary key and must be unique.

## Keys & Relationships
- `farm_id` (FK) -> `dim_farm.farm_id`
- `crop_id` (FK) -> `dim_crop.crop_id`
- `date_id` (FK) -> `dim_time.date_id`

## Data Quality Rules
- **Non-null constraints**: Primary keys and Foreign keys must not be null.
- **Referential Integrity**: All foreign keys must exist in their respective dimensions.
- **De-duplication**: In case of duplicate `sale_id`, the record with the latest `sale_date` (and highest `revenue_fcfa` as tie-breaker) is kept.

## Units & Formats
- `quantity_tons`: Weight in metric tons (2 decimal precision).
- `sale_price_fcfa_per_kg`: Unit price in FCFA per kilogram (integer).
- `revenue_fcfa`: Total revenue in FCFA (integer).
- `sale_date`: ISO 8601 Date (YYYY-MM-DD).
