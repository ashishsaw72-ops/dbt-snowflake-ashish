select
    customers.customer_key,
    customers.customer_name,
    customers.market_segment,
    customers.account_balance,
    nations.nation_name,
    sales_regions.region_name
from {{ ref('stg_tpch__customers') }} as customers
left join {{ ref('stg_tpch__nations') }} as nations
    on customers.nation_key = nations.nation_key
left join {{ ref('stg_tpch__regions') }} as sales_regions
    on nations.region_key = sales_regions.region_key
