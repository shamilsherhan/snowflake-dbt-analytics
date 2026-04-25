{% macro generate_schema_name(custom_schema_name, node) -%}

    {#
        Override the default schema name generation.
        - In production (target = 'prod'), use the custom schema name directly.
        - In other environments, prefix the custom schema with the target schema
          to isolate dev/staging work.
    #}

    {%- set default_schema = target.schema -%}

    {%- if custom_schema_name is none -%}
        {{ default_schema }}
    {%- elif target.name == 'prod' -%}
        {{ custom_schema_name | trim }}
    {%- else -%}
        {{ default_schema }}_{{ custom_schema_name | trim }}
    {%- endif -%}

{%- endmacro %}
