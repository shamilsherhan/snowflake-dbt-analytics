-- Ensure all order quantities are positive.
-- This test will fail if any orders have zero or negative quantities.

select
    order_id,
    order_quantity

from {{ ref('fct_orders') }}
where order_quantity <= 0
