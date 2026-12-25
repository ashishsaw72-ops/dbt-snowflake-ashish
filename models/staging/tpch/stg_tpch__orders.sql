select
    o_orderkey as order_key,
    o_custkey as customer_key,
    o_orderstatus as order_status_code,
    o_orderpriority as order_priority,
    o_orderdate as order_date,
    o_totalprice as order_total_amount
from {{ source('tpch', 'orders') }}
