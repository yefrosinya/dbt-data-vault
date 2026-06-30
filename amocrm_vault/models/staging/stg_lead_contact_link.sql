WITH source AS (
    SELECT lead_id, contacts, db_created_at
    FROM {{ source('amo_raw', 'leads') }}
    WHERE contacts IS NOT NULL
),

parsed AS (
    SELECT
        s.lead_id,
        (c::jsonb)->>'id' AS contact_id,
        ((c::jsonb)->>'is_main')::boolean AS is_main,
        s.db_created_at AS load_datetime,
        'amo_raw.leads.contacts' AS record_source
    FROM source s,
         LATERAL unnest(s.contacts) AS c
),

hashed AS (
    SELECT
        lead_id::bigint,
        contact_id::bigint,
        is_main,
        load_datetime,
        record_source,
        decode(md5(coalesce(cast(lead_id as varchar), '')), 'hex') AS lead_hk,
        decode(md5(coalesce(cast(contact_id as varchar), '')), 'hex') AS contact_hk,
        decode(md5(
            coalesce(cast(lead_id as varchar), '') || '||' ||
            coalesce(cast(contact_id as varchar), '')
        ), 'hex') AS lead_contact_hk
    FROM parsed
    WHERE contact_id IS NOT NULL
)

SELECT * FROM hashed
