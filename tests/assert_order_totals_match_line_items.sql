-- Order header totals must match their line items (tolerance covers per-line rounding).
select
    orders.order_key,
    orders.order_total_amount,
    line_items.total_amount
from {{ ref('stg_tpch__orders') }} as orders
inner join {{ ref('int_line_items_by_order') }} as line_items
    on orders.order_key = line_items.order_key
where abs(orders.order_total_amount - line_items.total_amount) > 1
