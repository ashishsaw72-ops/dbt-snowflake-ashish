select
    orders.order_date,
    customers.region_name,
    customers.market_segment,
    count(*) as order_count,
    sum(orders.net_amount) as net_revenue
from {{ ref('fct_orders') }} as orders
inner join {{ ref('dim_customers') }} as customers
    on orders.customer_key = customers.customer_key
group by
    orders.order_date,
    customers.region_name,
    customers.market_segment
