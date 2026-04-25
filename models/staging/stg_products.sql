with source as (

    select * from {{ source('raw', 'products') }}

),

renamed as (

    select
        product_id::int                         as product_id,
        trim(product_name)                      as product_name,
        trim(sku)                               as sku,
        category_id::int                        as category_id,
        unit_price_cents::int                   as unit_price_cents,
        weight_kg::numeric(10, 3)               as weight_kg,
        trim(unit_of_measure)                   as unit_of_measure,
        case
            when lower(is_active) in ('true', '1', 'yes') then true
            else false
        end                                     as is_active,
        created_at::timestamp_ntz               as created_at,
        updated_at::timestamp_ntz               as updated_at

    from source
    where product_id is not null

)

select * from renamed
