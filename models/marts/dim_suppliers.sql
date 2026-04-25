with suppliers as (

    select * from {{ ref('stg_suppliers') }}

),

supplier_metrics as (

    select
        supplier_id,
        count(*)                                    as total_orders,
        sum(order_quantity)                         as total_units_ordered,
        avg(case when is_late_delivery then 1 else 0 end)
            as late_delivery_rate,
        min(order_date)                             as first_order_date,
        max(order_date)                             as last_order_date

    from {{ ref('int_order_items_enriched') }}
    group by supplier_id

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['suppliers.supplier_id']) }}
            as supplier_key,
        suppliers.supplier_id,
        suppliers.supplier_name,
        suppliers.contact_name,
        suppliers.contact_email,
        suppliers.phone_number,
        suppliers.address_line_1,
        suppliers.city,
        suppliers.state_province,
        suppliers.country_code,
        suppliers.country,
        suppliers.region,
        suppliers.lead_time_days,
        suppliers.supplier_rating,
        suppliers.is_active,
        coalesce(supplier_metrics.total_orders, 0)          as total_orders,
        coalesce(supplier_metrics.total_units_ordered, 0)   as total_units_ordered,
        supplier_metrics.late_delivery_rate,
        supplier_metrics.first_order_date,
        supplier_metrics.last_order_date,
        suppliers.created_at,
        suppliers.updated_at

    from suppliers
    left join supplier_metrics
        on suppliers.supplier_id = supplier_metrics.supplier_id

)

select * from final
