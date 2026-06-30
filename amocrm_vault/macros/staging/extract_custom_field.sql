{% macro extract_custom_field(column, field_id, field_type='text') %}
    (
        SELECT
            {% if field_type == 'numeric' %}
                (elem::jsonb->'values'->0->>'value')::numeric
            {% elif field_type == 'date' %}
                to_timestamp((elem::jsonb->'values'->0->>'value')::bigint)
            {% else %}
                elem::jsonb->'values'->0->>'value'
            {% endif %}
        FROM unnest({{ column }}) AS elem
        WHERE (elem::jsonb->>'field_id')::bigint = {{ field_id }}
        LIMIT 1
    )
{% endmacro %}
