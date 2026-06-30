WITH source AS (
    SELECT lead_id, companies, db_created_at
    FROM {{ source('amo_raw', 'leads') }}
    WHERE companies IS NOT NULL
),

parsed AS (
    SELECT
        s.lead_id,
        (c::jsonb)->>'id' AS company_id,
        s.db_created_at AS load_datetime,
        'amo_raw.leads.companies' AS record_source
    FROM source s,
         LATERAL unnest(s.companies) AS c
),

hashed AS (
    SELECT
        lead_id::bigint,
        company_id::bigint,
        load_datetime,
        record_source,
        decode(md5(coalesce(cast(lead_id as varchar), '')), 'hex') AS lead_hk,
        decode(md5(coalesce(cast(company_id as varchar), '')), 'hex') AS company_hk,
        decode(md5(
            coalesce(cast(lead_id as varchar), '') || '||' ||
            coalesce(cast(company_id as varchar), '')
        ), 'hex') AS lead_company_hk
    FROM parsed
    WHERE company_id IS NOT NULL
)

SELECT * FROM hashed
