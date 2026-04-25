-- Supply Chain KPI Dashboard Query
-- Run this analysis to compute key supply chain performance metrics.

with order_metrics as (

    select
        d.year,
        d.quarter,
        d.month_name,
        d.year_month,
        count(distinct o.order_id)                              as total_orders,
        sum(o.order_quantity)                                    as total_units_ordered,
        sum(o.gross_amount_dollars)                              as gross_revenue_dollars,
        sum(o.net_amount_dollars)                                as net_revenue_dollars,
        sum(o.discount_dollars)                                  as total_discounts_dollars,
        avg(o.net_amount_dollars)                                as avg_order_value_dollars,
        count(distinct o.product_key)                            as unique_products_ordered,
        count(distinct o.supplier_key)                           as unique_suppliers_used,
        sum(case when o.order_status = 'CANCELLED' then 1 else 0 end)
            as cancelled_orders,
        sum(case when o.is_late_delivery then 1 else 0 end)     as late_deliveries,
        avg(o.actual_lead_time_days)                             as avg_actual_lead_time_days,
        avg(o.expected_lead_time_days)                           as avg_expected_lead_time_days

    from {{ ref('fct_orders') }}           as o
    inner join {{ ref('dim_dates') }}      as d
        on o.order_date_key = d.date_key

    group by d.year, d.quarter, d.month_name, d.year_month

),

inventory_metrics as (

    select
        d.year,
        d.year_month,
        sum(im.receipts)                                        as total_receipts,
        sum(im.shipments)                                       as total_shipments,
        sum(im.returns)                                         as total_returns,
        avg(im.ending_quantity_on_hand)                         as avg_quantity_on_hand,
        count(distinct im.product_key)                          as products_with_movement

    from {{ ref('fct_inventory_movements') }}  as im
    inner join {{ ref('dim_dates') }}           as d
        on im.movement_date_key = d.date_key

    group by d.year, d.year_month

),

combined as (

    select
        om.year,
        om.quarter,
        om.month_name,
        om.year_month,

        -- Order KPIs
        om.total_orders,
        om.total_units_ordered,
        om.gross_revenue_dollars,
        om.net_revenue_dollars,
        om.total_discounts_dollars,
        om.avg_order_value_dollars,
        om.unique_products_ordered,
        om.unique_suppliers_used,
        om.cancelled_orders,
        round(om.cancelled_orders::float / nullif(om.total_orders, 0) * 100, 2)
            as cancellation_rate_pct,
        om.late_deliveries,
        round(om.late_deliveries::float / nullif(om.total_orders, 0) * 100, 2)
            as late_delivery_rate_pct,
        om.avg_actual_lead_time_days,
        om.avg_expected_lead_time_days,

        -- Inventory KPIs
        im.total_receipts,
        im.total_shipments,
        im.total_returns,
        im.avg_quantity_on_hand,
        im.products_with_movement

    from order_metrics      as om
    left join inventory_metrics  as im
        on om.year_month = im.year_month

)

select *
from combined
order by year_month
