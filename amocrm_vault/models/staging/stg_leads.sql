WITH source AS (
    SELECT * FROM {{ source('amo_raw', 'leads') }}
),

staged AS (
    SELECT
        lead_id,
        name AS lead_name,
        lead_link,
        price,
        responsible_user_id,
        group_id,
        status_id,
        pipeline_id::bigint AS pipeline_id,
        loss_reason_id::bigint AS loss_reason_id,
        source_id::bigint AS source_id,
        created_by,
        updated_by,
        created_at,
        updated_at,
        closed_at,
        is_deleted,
        closest_task_at,
        account_id,
        score,

        {{ extract_custom_field('custom_fields_values', 100001, 'text') }}    AS cf_source,
        {{ extract_custom_field('custom_fields_values', 100002, 'text') }}    AS cf_utm_source,
        {{ extract_custom_field('custom_fields_values', 100003, 'text') }}    AS cf_utm_medium,
        {{ extract_custom_field('custom_fields_values', 100004, 'numeric') }} AS cf_project_budget,
        {{ extract_custom_field('custom_fields_values', 100005, 'text') }}    AS cf_service_type,
        {{ extract_custom_field('custom_fields_values', 100006, 'text') }}    AS cf_region,

        project_src,
        db_created_at AS load_datetime,
        'amo_raw.leads' AS record_source
    FROM source
),

hashed AS (
    SELECT
        *,
        decode(md5(coalesce(cast(lead_id as varchar), '')), 'hex') AS lead_hk,
        decode(md5(coalesce(cast(responsible_user_id as varchar), '')), 'hex') AS responsible_user_hk,
        decode(md5(
            coalesce(cast(lead_name as varchar), '') || '||' ||
            coalesce(cast(price as varchar), '') || '||' ||
            coalesce(cast(status_id as varchar), '') || '||' ||
            coalesce(cast(pipeline_id as varchar), '') || '||' ||
            coalesce(cast(is_deleted as varchar), '') || '||' ||
            coalesce(cast(score as varchar), '')
        ), 'hex') AS lead_details_hashdiff,
        decode(md5(
            coalesce(cast(cf_source as varchar), '') || '||' ||
            coalesce(cast(cf_utm_source as varchar), '') || '||' ||
            coalesce(cast(cf_utm_medium as varchar), '') || '||' ||
            coalesce(cast(cf_project_budget as varchar), '') || '||' ||
            coalesce(cast(cf_service_type as varchar), '') || '||' ||
            coalesce(cast(cf_region as varchar), '')
        ), 'hex') AS lead_cf_hashdiff
    FROM staged
)

SELECT * FROM hashed
