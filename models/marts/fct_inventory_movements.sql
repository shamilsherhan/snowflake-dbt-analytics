{{
    config(
        materialized='incremental',
        unique_key='movement_key',
        on_schema_change='sync_all_columns'
    )
}}

with snapshots as (

    select * from {{ ref('int_inventory_snapshots') }}

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['product_id', 'warehouse_location', 'movement_date']) }}
            as movement_key,
        {{ dbt_utils.generate_surrogate_key(['product_id']) }}
            as product_key,
        to_char(movement_date, 'YYYYMMDD')::int  as movement_date_key,
        product_id,
        product_name,
        sku,
        warehouse_location,
        movement_date,
        receipts,
        shipments,
        returns,
        adjustments,
        transfers,
        net_change,
        ending_quantity_on_hand,
        movement_count

    from snapshots

    {% if is_incremental() %}
    where movement_date > (select max(movement_date) from {{ this }})
    {% endif %}

)

select * from final
