{# Drops the schemas one pull request created. Refuses to run outside the ci target. #}
{% macro drop_ci_schemas() %}
    {% if target.name != 'ci' or not target.schema.lower().startswith('ci_pr_') %}
        {{ exceptions.raise_compiler_error("drop_ci_schemas only runs on target ci with a ci_pr_ schema") }}
    {% endif %}
    {% set found = run_query(
        "select schema_name from " ~ target.database ~ ".information_schema.schemata "
        ~ "where schema_name = upper('" ~ target.schema ~ "') "
        ~ "or startswith(schema_name, upper('" ~ target.schema ~ "_'))"
    ) %}
    {% for row in found.rows %}
        {% do log("Dropping " ~ target.database ~ "." ~ row[0], info=true) %}
        {% do run_query('drop schema if exists ' ~ target.database ~ '."' ~ row[0] ~ '" cascade') %}
    {% endfor %}
{% endmacro %}
