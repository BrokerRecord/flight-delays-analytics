{# Utilise "marts" au lieu de "dbt_marts" comme nom de schéma. #}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {{ custom_schema_name | trim if custom_schema_name else target.schema }}
{%- endmacro %}
