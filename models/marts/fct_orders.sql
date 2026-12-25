{{
    config(
        materialized='incremental',
        unique_key='order_key',
        incremental_strategy='merge',
        on_schema_change='append_new_columns',
        cluster_by=['order_date']
    )
}}

select
    orders.order_key,
    orders.customer_key,
    orders.order_date,
    statuses.order_status,
    orders.order_priority,
    line_items.line_item_count,
    line_items.total_quantity,
    line_items.gross_amount,
    line_items.net_amount,
    orders.order_total_amount
from {{ ref('stg_tpch__orders') }} as orders
left join {{ ref('int_line_items_by_order') }} as line_items
    on orders.order_key = line_items.order_key
left join {{ ref('order_statuses') }} as statuses
    on orders.order_status_code = statuses.order_status_code
{% if is_incremental() %}
    where orders.order_date >= (
        select
            coalesce(max(existing.order_date), '1900-01-01'::date)
            - {{ var('incremental_lookback_days') }}
        from {{ this }} as existing
    )
{% endif %}
