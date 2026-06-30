{{- config(materialized='incremental', unique_key=['contact_hk', 'load_datetime']) -}}

{%- set src_pk = 'contact_hk' -%}
{%- set src_hashdiff = 'contact_details_hashdiff' -%}
{%- set src_payload = ['contact_name', 'first_name', 'last_name',
                        'responsible_user_id', 'is_deleted'] -%}
{%- set src_eff = 'load_datetime' -%}
{%- set src_ldts = 'load_datetime' -%}
{%- set src_source = 'record_source' -%}

{%- set source_model = 'stg_contacts' -%}

{{ automate_dv.sat(src_pk=src_pk,
                   src_hashdiff=src_hashdiff,
                   src_payload=src_payload,
                   src_eff=src_eff,
                   src_ldts=src_ldts,
                   src_source=src_source,
                   source_model=source_model) }}
