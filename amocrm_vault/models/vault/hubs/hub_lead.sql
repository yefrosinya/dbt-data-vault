{{- config(materialized='incremental', unique_key='lead_hk') -}}

{%- set src_pk = 'lead_hk' -%}
{%- set src_nk = 'lead_id' -%}
{%- set src_ldts = 'load_datetime' -%}
{%- set src_source = 'record_source' -%}

{%- set source_model = 'stg_leads' -%}

{{ automate_dv.hub(src_pk=src_pk,
                   src_nk=src_nk,
                   src_ldts=src_ldts,
                   src_source=src_source,
                   source_model=source_model) }}
