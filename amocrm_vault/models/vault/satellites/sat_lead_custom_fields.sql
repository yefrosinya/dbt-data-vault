{{- config(materialized='incremental', unique_key=['lead_hk', 'load_datetime']) -}}

{%- set src_pk = 'lead_hk' -%}
{%- set src_hashdiff = 'lead_cf_hashdiff' -%}
{%- set src_payload = ['cf_source', 'cf_utm_source', 'cf_utm_medium',
                        'cf_project_budget', 'cf_service_type', 'cf_region'] -%}
{%- set src_eff = 'load_datetime' -%}
{%- set src_ldts = 'load_datetime' -%}
{%- set src_source = 'record_source' -%}

{%- set source_model = 'stg_leads' -%}

{{ automate_dv.sat(src_pk=src_pk,
                   src_hashdiff=src_hashdiff,
                   src_payload=src_payload,
                   src_eff=src_eff,
                   src_ldts=src_ldts,
                   src_source=src_source,
                   source_model=source_model) }}
