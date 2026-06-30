{{- config(materialized='incremental', unique_key='company_hk') -}}

{%- set src_pk = 'company_hk' -%}
{%- set src_nk = 'company_id' -%}
{%- set src_ldts = 'load_datetime' -%}
{%- set src_source = 'record_source' -%}

{%- set source_model = 'stg_companies' -%}

{{ automate_dv.hub(src_pk=src_pk,
                   src_nk=src_nk,
                   src_ldts=src_ldts,
                   src_source=src_source,
                   source_model=source_model) }}
