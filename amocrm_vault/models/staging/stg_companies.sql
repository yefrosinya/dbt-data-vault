WITH source AS (
    SELECT * FROM {{ source('amo_raw', 'companies') }}
),

staged AS (
    SELECT
        company_id,
        name AS company_name,
        company_link,
        responsible_user_id,
        group_id,
        created_by,
        updated_by,
        created_at,
        updated_at,
        closest_task_at,
        is_deleted,
        account_id,

        {{ extract_custom_field('custom_fields_values', 300001, 'text') }}    AS cf_inn,
        {{ extract_custom_field('custom_fields_values', 300002, 'text') }}    AS cf_industry,
        {{ extract_custom_field('custom_fields_values', 300003, 'numeric') }} AS cf_employee_count,

        project_src,
        db_created_at AS load_datetime,
        'amo_raw.companies' AS record_source
    FROM source
),

hashed AS (
    SELECT
        *,
        decode(md5(coalesce(cast(company_id as varchar), '')), 'hex') AS company_hk,
        decode(md5(
            coalesce(cast(company_name as varchar), '') || '||' ||
            coalesce(cast(is_deleted as varchar), '') || '||' ||
            coalesce(cast(cf_inn as varchar), '') || '||' ||
            coalesce(cast(cf_industry as varchar), '') || '||' ||
            coalesce(cast(cf_employee_count as varchar), '')
        ), 'hex') AS company_details_hashdiff
    FROM staged
)

SELECT * FROM hashed
