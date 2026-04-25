with inventory as (

    select * from {{ ref('stg_inventory') }}

),

products as (

    select * from {{ ref('stg_products') }}

),

daily_movements as (

    select
        product_id,
        warehouse_location,
        movement_date,
        sum(case when movement_type = 'RECEIPT'    then quantity_changed else 0 end) as receipts,
        sum(case when movement_type = 'SHIPMENT'   then abs(quantity_changed) else 0 end) as shipments,
        sum(case when movement_type = 'RETURN'     then quantity_changed else 0 end) as returns,
        sum(case when movement_type = 'ADJUSTMENT' then quantity_changed else 0 end) as adjustments,
        sum(case when movement_type = 'TRANSFER'   then quantity_changed else 0 end) as transfers,
        sum(quantity_changed)                       as net_change,
        max(quantity_on_hand)                       as ending_quantity_on_hand,
        count(*)                                    as movement_count

    from inventory
    group by product_id, warehouse_location, movement_date

),

enriched as (

    select
        daily_movements.product_id,
        products.product_name,
        products.sku,
        daily_movements.warehouse_location,
        daily_movements.movement_date,
        daily_movements.receipts,
        daily_movements.shipments,
        daily_movements.returns,
        daily_movements.adjustments,
        daily_movements.transfers,
        daily_movements.net_change,
        daily_movements.ending_quantity_on_hand,
        daily_movements.movement_count

    from daily_movements
    left join products
        on daily_movements.product_id = products.product_id

)

select * from enriched
