WITH hub AS (
    SELECT * FROM {{ ref('hub_company') }}
),

sat_details AS (
    SELECT DISTINCT ON (company_hk)
        company_hk,
        company_name,
        is_deleted,
        cf_inn,
        cf_industry,
        cf_employee_count
    FROM {{ ref('sat_company_details') }}
    ORDER BY company_hk, load_datetime DESC
)

SELECT
    h.company_hk,
    h.company_id,
    sd.company_name,
    sd.is_deleted,
    sd.cf_inn AS inn,
    sd.cf_industry AS industry,
    sd.cf_employee_count AS employee_count,
    h.load_datetime AS first_seen_at
FROM hub h
LEFT JOIN sat_details sd ON h.company_hk = sd.company_hk
