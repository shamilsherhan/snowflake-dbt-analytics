with source as (

    select * from {{ source('raw', 'inventory') }}

),

renamed as (

    select
        inventory_id::int                       as inventory_id,
        product_id::int                         as product_id,
        trim(warehouse_location)                as warehouse_location,
        trim(upper(movement_type))              as movement_type,
        quantity_changed::int                   as quantity_changed,
        quantity_on_hand::int                   as quantity_on_hand,
        movement_date::date                     as movement_date,
        trim(reference_number)                  as reference_number,
        trim(notes)                             as movement_notes,
        created_at::timestamp_ntz               as created_at

    from source
    where inventory_id is not null

)

select * from renamed
