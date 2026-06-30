WITH source AS (
    SELECT * FROM {{ source('amo_raw', 'contacts') }}
),

staged AS (
    SELECT
        contact_id,
        name AS contact_name,
        contact_link,
        first_name,
        last_name,
        responsible_user_id,
        group_id,
        created_by,
        updated_by,
        created_at,
        updated_at,
        is_deleted,
        closest_task_at,
        account_id,

        {{ extract_custom_field('custom_fields_values', 200001, 'text') }} AS cf_phone,
        {{ extract_custom_field('custom_fields_values', 200002, 'text') }} AS cf_email,
        {{ extract_custom_field('custom_fields_values', 200003, 'text') }} AS cf_position,
        {{ extract_custom_field('custom_fields_values', 200004, 'text') }} AS cf_telegram,

        project_src,
        db_created_at AS load_datetime,
        'amo_raw.contacts' AS record_source
    FROM source
),

hashed AS (
    SELECT
        *,
        decode(md5(coalesce(cast(contact_id as varchar), '')), 'hex') AS contact_hk,
        decode(md5(
            coalesce(cast(contact_name as varchar), '') || '||' ||
            coalesce(cast(first_name as varchar), '') || '||' ||
            coalesce(cast(last_name as varchar), '') || '||' ||
            coalesce(cast(responsible_user_id as varchar), '') || '||' ||
            coalesce(cast(is_deleted as varchar), '')
        ), 'hex') AS contact_details_hashdiff,
        decode(md5(
            coalesce(cast(cf_phone as varchar), '') || '||' ||
            coalesce(cast(cf_email as varchar), '') || '||' ||
            coalesce(cast(cf_position as varchar), '') || '||' ||
            coalesce(cast(cf_telegram as varchar), '')
        ), 'hex') AS contact_cf_hashdiff
    FROM staged
)

SELECT * FROM hashed
