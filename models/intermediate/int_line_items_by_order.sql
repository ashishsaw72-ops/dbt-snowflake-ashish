select
    order_key,
    count(*) as line_item_count,
    sum(quantity) as total_quantity,
    sum(gross_amount) as gross_amount,
    sum(net_amount) as net_amount,
    sum(total_amount) as total_amount
from {{ ref('stg_tpch__line_items') }}
group by order_key
