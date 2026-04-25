with orders as (

    select * from {{ ref('stg_orders') }}

),

products as (

    select * from {{ ref('stg_products') }}

),

suppliers as (

    select * from {{ ref('stg_suppliers') }}

),

enriched as (

    select
        orders.order_id,
        orders.order_date,
        orders.expected_delivery_date,
        orders.actual_delivery_date,
        orders.order_status,

        -- Product details
        orders.product_id,
        products.product_name,
        products.sku,
        products.category_id,

        -- Supplier details
        orders.supplier_id,
        suppliers.supplier_name,
        suppliers.country         as supplier_country,
        suppliers.region          as supplier_region,
        suppliers.lead_time_days  as supplier_lead_time_days,

        -- Measures
        orders.order_quantity,
        {{ cents_to_dollars('orders.unit_price_cents') }}   as unit_price_dollars,
        {{ cents_to_dollars('orders.discount_cents') }}     as discount_dollars,
        {{ cents_to_dollars('orders.unit_price_cents') }} * orders.order_quantity
            as gross_amount_dollars,
        ({{ cents_to_dollars('orders.unit_price_cents') }} * orders.order_quantity)
            - {{ cents_to_dollars('orders.discount_cents') }}
            as net_amount_dollars,

        -- Delivery metrics
        datediff('day', orders.order_date, orders.expected_delivery_date)
            as expected_lead_time_days,
        datediff('day', orders.order_date, orders.actual_delivery_date)
            as actual_lead_time_days,
        case
            when orders.actual_delivery_date > orders.expected_delivery_date
                then true
            else false
        end as is_late_delivery,

        orders.created_at,
        orders.updated_at

    from orders
    left join products
        on orders.product_id = products.product_id
    left join suppliers
        on orders.supplier_id = suppliers.supplier_id

)

select * from enriched
