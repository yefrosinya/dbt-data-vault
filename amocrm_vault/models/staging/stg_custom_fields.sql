SELECT
    field_id,
    name AS field_name,
    custom_field_link,
    code,
    sort,
    type AS field_type,
    entity_type,
    is_predefined,
    is_deletable,
    account_id,
    is_api_only,
    project_src,
    db_created_at AS load_datetime,
    'amo_raw.custom_fields' AS record_source
FROM {{ source('amo_raw', 'custom_fields') }}
