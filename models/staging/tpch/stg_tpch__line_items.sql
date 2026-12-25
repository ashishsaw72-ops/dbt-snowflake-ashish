select
    l_orderkey as order_key,
    l_linenumber as line_number,
    l_quantity as quantity,
    l_extendedprice as gross_amount,
    l_discount as discount_rate,
    l_tax as tax_rate,
    l_extendedprice * (1 - l_discount) as net_amount,
    l_extendedprice * (1 - l_discount) * (1 + l_tax) as total_amount
from {{ source('tpch', 'lineitem') }}
