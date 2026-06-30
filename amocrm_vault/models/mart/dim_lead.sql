WITH hub AS (
    SELECT * FROM {{ ref('hub_lead') }}
),

sat_details AS (
    SELECT DISTINCT ON (lead_hk)
        lead_hk,
        lead_name,
        price,
        status_id,
        pipeline_id,
        is_deleted,
        score
    FROM {{ ref('sat_lead_details') }}
    ORDER BY lead_hk, load_datetime DESC
),

sat_cf AS (
    SELECT DISTINCT ON (lead_hk)
        lead_hk,
        cf_source,
        cf_utm_source,
        cf_utm_medium,
        cf_project_budget,
        cf_service_type,
        cf_region
    FROM {{ ref('sat_lead_custom_fields') }}
    ORDER BY lead_hk, load_datetime DESC
)

SELECT
    h.lead_hk,
    h.lead_id,
    sd.lead_name,
    sd.price,
    sd.status_id,
    sd.pipeline_id,
    sd.is_deleted,
    sd.score,
    sc.cf_source AS lead_source,
    sc.cf_utm_source AS utm_source,
    sc.cf_utm_medium AS utm_medium,
    sc.cf_project_budget AS project_budget,
    sc.cf_service_type AS service_type,
    sc.cf_region AS region,
    h.load_datetime AS first_seen_at
FROM hub h
LEFT JOIN sat_details sd ON h.lead_hk = sd.lead_hk
LEFT JOIN sat_cf sc ON h.lead_hk = sc.lead_hk
