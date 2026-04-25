with date_spine as (

    {{ dbt_utils.date_spine(
        datepart="day",
        start_date="cast('" ~ var('date_spine_start') ~ "' as date)",
        end_date="cast('" ~ var('date_spine_end') ~ "' as date)"
    ) }}

),

final as (

    select
        to_char(date_day, 'YYYYMMDD')::int     as date_key,
        date_day                                as full_date,
        extract(year from date_day)             as year,
        extract(quarter from date_day)          as quarter,
        extract(month from date_day)            as month_number,
        to_char(date_day, 'Mon')                as month_short_name,
        to_char(date_day, 'Month')              as month_name,
        extract(week from date_day)             as week_of_year,
        extract(dayofweek from date_day)        as day_of_week_number,
        to_char(date_day, 'Dy')                 as day_of_week_short,
        to_char(date_day, 'Day')                as day_of_week_name,
        extract(day from date_day)              as day_of_month,
        extract(dayofyear from date_day)        as day_of_year,
        case
            when extract(dayofweek from date_day) in (0, 6)
                then true
            else false
        end                                     as is_weekend,
        date_trunc('month', date_day)           as first_day_of_month,
        last_day(date_day, 'month')             as last_day_of_month,
        date_trunc('quarter', date_day)         as first_day_of_quarter,
        last_day(date_day, 'quarter')           as last_day_of_quarter,
        date_trunc('year', date_day)            as first_day_of_year,
        last_day(date_day, 'year')              as last_day_of_year,
        'Q' || extract(quarter from date_day) || ' ' || extract(year from date_day)
            as quarter_label,
        extract(year from date_day)::text || '-' || lpad(extract(month from date_day)::text, 2, '0')
            as year_month

    from date_spine

)

select * from final
