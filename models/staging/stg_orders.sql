with source as (

    select * from {{ source('raw', 'orders') }}

),

renamed as (

    select
        order_id::int                           as order_id,
        product_id::int                         as product_id,
        supplier_id::int                        as supplier_id,
        order_date::date                        as order_date,
        expected_delivery_date::date            as expected_delivery_date,
        actual_delivery_date::date              as actual_delivery_date,
        quantity::int                           as order_quantity,
        unit_price_cents::int                   as unit_price_cents,
        discount_cents::int                     as discount_cents,
        trim(upper(status))                     as order_status,
        trim(order_notes)                       as order_notes,
        created_at::timestamp_ntz               as created_at,
        updated_at::timestamp_ntz               as updated_at

    from source
    where order_id is not null

)

select * from renamed
