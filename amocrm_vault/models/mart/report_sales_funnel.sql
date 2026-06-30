WITH leads_with_details AS (
    SELECT
        dl.lead_hk,
        dl.lead_id,
        dl.lead_name,
        dl.price,
        dl.status_id,
        dl.pipeline_id,
        dl.lead_source,
        dl.utm_source,
        dl.service_type,
        dl.region,
        dl.is_deleted
    FROM {{ ref('dim_lead') }} dl
    WHERE dl.is_deleted IS DISTINCT FROM true
),

lead_contacts AS (
    SELECT
        lc.lead_hk,
        count(DISTINCT lc.contact_hk) AS contacts_count
    FROM {{ ref('link_lead_contact') }} lc
    GROUP BY lc.lead_hk
),

lead_companies AS (
    SELECT
        lc.lead_hk,
        count(DISTINCT lc.company_hk) AS companies_count
    FROM {{ ref('link_lead_company') }} lc
    GROUP BY lc.lead_hk
)

SELECT
    l.pipeline_id,
    l.status_id,
    l.lead_source,
    l.service_type,
    l.region,
    count(DISTINCT l.lead_id) AS leads_count,
    avg(l.price) AS avg_price,
    sum(l.price) AS total_price,
    avg(lcon.contacts_count) AS avg_contacts_per_lead,
    count(DISTINCT CASE WHEN lcom.companies_count > 0 THEN l.lead_hk END) AS leads_with_company
FROM leads_with_details l
LEFT JOIN lead_contacts lcon ON l.lead_hk = lcon.lead_hk
LEFT JOIN lead_companies lcom ON l.lead_hk = lcom.lead_hk
GROUP BY
    l.pipeline_id,
    l.status_id,
    l.lead_source,
    l.service_type,
    l.region
ORDER BY
    l.pipeline_id,
    l.status_id
