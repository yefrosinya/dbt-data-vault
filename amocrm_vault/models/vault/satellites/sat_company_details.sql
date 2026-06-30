{{- config(materialized='incremental', unique_key=['company_hk', 'load_datetime']) -}}

{%- set src_pk = 'company_hk' -%}
{%- set src_hashdiff = 'company_details_hashdiff' -%}
{%- set src_payload = ['company_name', 'is_deleted', 'cf_inn', 'cf_industry', 'cf_employee_count'] -%}
{%- set src_eff = 'load_datetime' -%}
{%- set src_ldts = 'load_datetime' -%}
{%- set src_source = 'record_source' -%}

{%- set source_model = 'stg_companies' -%}

{{ automate_dv.sat(src_pk=src_pk,
                   src_hashdiff=src_hashdiff,
                   src_payload=src_payload,
                   src_eff=src_eff,
                   src_ldts=src_ldts,
                   src_source=src_source,
                   source_model=source_model) }}
