WITH hub AS (
    SELECT * FROM {{ ref('hub_contact') }}
),

sat_details AS (
    SELECT DISTINCT ON (contact_hk)
        contact_hk,
        contact_name,
        first_name,
        last_name,
        responsible_user_id,
        is_deleted
    FROM {{ ref('sat_contact_details') }}
    ORDER BY contact_hk, load_datetime DESC
),

sat_cf AS (
    SELECT DISTINCT ON (contact_hk)
        contact_hk,
        cf_phone,
        cf_email,
        cf_position,
        cf_telegram
    FROM {{ ref('sat_contact_custom_fields') }}
    ORDER BY contact_hk, load_datetime DESC
)

SELECT
    h.contact_hk,
    h.contact_id,
    sd.contact_name,
    sd.first_name,
    sd.last_name,
    sd.responsible_user_id,
    sd.is_deleted,
    sc.cf_phone AS phone,
    sc.cf_email AS email,
    sc.cf_position AS position,
    sc.cf_telegram AS telegram,
    h.load_datetime AS first_seen_at
FROM hub h
LEFT JOIN sat_details sd ON h.contact_hk = sd.contact_hk
LEFT JOIN sat_cf sc ON h.contact_hk = sc.contact_hk
