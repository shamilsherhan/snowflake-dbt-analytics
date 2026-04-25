{% macro cents_to_dollars(column_name, decimal_places=2) %}

    {#
        Convert a column storing monetary values in cents to dollars.

        Args:
            column_name (str): The column containing the value in cents.
            decimal_places (int): Number of decimal places to round to. Default is 2.

        Usage:
            {{ cents_to_dollars('unit_price_cents') }}
            {{ cents_to_dollars('discount_cents', 4) }}
    #}

    round(cast({{ column_name }} as numeric(18, 4)) / 100.0, {{ decimal_places }})

{% endmacro %}
