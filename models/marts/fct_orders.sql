{{
    config(
        materialized='incremental',
        unique_key='order_key',
        on_schema_change='sync_all_columns'
    )
}}

with order_items as (

    select * from {{ ref('int_order_items_enriched') }}

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['order_id']) }}  as order_key,
        order_id,
        order_date,
        {{ dbt_utils.generate_surrogate_key(['product_id']) }} as product_key,
        {{ dbt_utils.generate_surrogate_key(['supplier_id']) }} as supplier_key,
        to_char(order_date, 'YYYYMMDD')::int                  as order_date_key,
        order_status,
        order_quantity,
        unit_price_dollars,
        discount_dollars,
        gross_amount_dollars,
        net_amount_dollars,
        expected_delivery_date,
        actual_delivery_date,
        expected_lead_time_days,
        actual_lead_time_days,
        is_late_delivery,
        created_at,
        updated_at

    from order_items

    {% if is_incremental() %}
    where updated_at > (select max(updated_at) from {{ this }})
    {% endif %}

)

select * from final
