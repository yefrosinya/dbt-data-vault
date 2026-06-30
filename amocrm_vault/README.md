# AmoCRM Data Vault (dbt + PostgreSQL)

Data Vault 2.0 pipeline built with dbt and automate-dv on PostgreSQL.

## Pipeline

```
amo_raw (raw tables) -> staging (views) -> vault (incremental) -> mart (tables)
```

## Quick Start

```bash
# 1. Create database and schemas
psql -c "CREATE DATABASE amocrm_dv;"
psql -d amocrm_dv -c "CREATE SCHEMA IF NOT EXISTS amo_raw; CREATE SCHEMA IF NOT EXISTS staging; CREATE SCHEMA IF NOT EXISTS vault; CREATE SCHEMA IF NOT EXISTS mart;"

# 2. Install dependencies
pip install dbt-postgres psycopg2-binary faker
cd amocrm_vault && dbt deps

# 3. Generate test data
python scripts/generate_data.py

# 4. Run full pipeline
dbt build
```

## Stack

- Database: PostgreSQL 18
- Transformations: dbt-core 1.12 + dbt-postgres
- Data Vault framework: automate-dv 0.11.5
- Data generation: Python + Faker + psycopg2

## Project Structure

- `models/staging/` - 7 staging views (type casting, JSON parsing, hashing)
- `models/vault/` - 11 incremental models (3 hubs, 3 links, 5 satellites)
- `models/mart/` - 4 business tables (dim_lead, dim_contact, dim_company, report_sales_funnel)
- `macros/` - custom macro for extracting values from `json[]` custom fields
- `scripts/` - Python script for generating realistic test data

## Testing

```bash
dbt test    # 38 tests (unique, not_null, relationships)
dbt build   # 59 steps total (21 models + 38 tests)
```
