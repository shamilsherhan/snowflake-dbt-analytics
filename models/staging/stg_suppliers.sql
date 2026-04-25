with source as (

    select * from {{ source('raw', 'suppliers') }}

),

renamed as (

    select
        supplier_id::int                        as supplier_id,
        trim(supplier_name)                     as supplier_name,
        trim(contact_name)                      as contact_name,
        trim(contact_email)                     as contact_email,
        trim(phone_number)                      as phone_number,
        trim(address_line_1)                    as address_line_1,
        trim(city)                              as city,
        trim(state_province)                    as state_province,
        trim(upper(country_code))               as country_code,
        trim(country)                           as country,
        trim(region)                            as region,
        lead_time_days::int                     as lead_time_days,
        rating::numeric(3, 2)                   as supplier_rating,
        case
            when lower(is_active) in ('true', '1', 'yes') then true
            else false
        end                                     as is_active,
        created_at::timestamp_ntz               as created_at,
        updated_at::timestamp_ntz               as updated_at

    from source
    where supplier_id is not null

)

select * from renamed
