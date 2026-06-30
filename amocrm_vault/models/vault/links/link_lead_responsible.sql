{{- config(materialized='incremental', unique_key='lead_responsible_hk') -}}

{%- set src_pk = 'lead_responsible_hk' -%}
{%- set src_fk = ['lead_hk', 'responsible_user_hk'] -%}
{%- set src_ldts = 'load_datetime' -%}
{%- set src_source = 'record_source' -%}

WITH source AS (
    SELECT
        *,
        decode(md5(
            coalesce(cast(lead_id as varchar), '') || '||' ||
            coalesce(cast(responsible_user_id as varchar), '')
        ), 'hex') AS lead_responsible_hk
    FROM {{ ref('stg_leads') }}
    WHERE responsible_user_id IS NOT NULL
)

SELECT * FROM (
    SELECT
        lead_responsible_hk,
        lead_hk,
        responsible_user_hk,
        load_datetime,
        record_source,
        ROW_NUMBER() OVER (
            PARTITION BY lead_responsible_hk
            ORDER BY load_datetime
        ) AS row_number
    FROM source
    WHERE lead_responsible_hk IS NOT NULL
      AND lead_hk IS NOT NULL
      AND responsible_user_hk IS NOT NULL
) AS ranked
WHERE row_number = 1
{% if is_incremental() %}
  AND lead_responsible_hk NOT IN (SELECT lead_responsible_hk FROM {{ this }})
{% endif %}
