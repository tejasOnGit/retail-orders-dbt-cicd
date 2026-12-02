-- Each row reports one date, region, and sales channel.
-- Count all order outcomes and recognise revenue from paid orders only.
select
    order_date,
    region,
    channel,
    count(*) as total_orders,
    count_if(order_status = 'paid') as paid_orders,
    count_if(order_status = 'cancelled') as cancelled_orders,
    count_if(order_status = 'refunded') as refunded_orders,
    sum(case when order_status = 'paid' then amount_usd else 0 end) as paid_revenue_usd
from {{ ref('stg_orders') }}
group by order_date, region, channel
