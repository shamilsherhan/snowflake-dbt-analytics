-- Ensure all order dates are not in the future and not unreasonably old.
-- This test will fail if any order has a date after today or before 2015-01-01.

select
    order_id,
    order_date

from {{ ref('fct_orders') }}
where order_date > current_date()
   or order_date < '2015-01-01'::date
