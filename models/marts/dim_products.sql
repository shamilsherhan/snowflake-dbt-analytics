with products as (

    select * from {{ ref('stg_products') }}

),

categories as (

    select * from {{ ref('seed_product_categories') }}

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['products.product_id']) }}
            as product_key,
        products.product_id,
        products.product_name,
        products.sku,
        products.category_id,
        categories.category_name,
        categories.department,
        {{ cents_to_dollars('products.unit_price_cents') }}  as unit_price_dollars,
        products.weight_kg,
        products.unit_of_measure,
        products.is_active,
        products.created_at,
        products.updated_at

    from products
    left join categories
        on products.category_id = categories.category_id

)

select * from final
