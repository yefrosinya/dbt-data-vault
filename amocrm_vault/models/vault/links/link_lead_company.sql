{{- config(materialized='incremental', unique_key='lead_company_hk') -}}

{%- set src_pk = 'lead_company_hk' -%}
{%- set src_fk = ['lead_hk', 'company_hk'] -%}
{%- set src_ldts = 'load_datetime' -%}
{%- set src_source = 'record_source' -%}

{%- set source_model = 'stg_lead_company_link' -%}

{{ automate_dv.link(src_pk=src_pk,
                    src_fk=src_fk,
                    src_ldts=src_ldts,
                    src_source=src_source,
                    source_model=source_model) }}
