-- A dbt data test fails when this query returns any rows.
with expected as (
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
),
actual as (
    -- Count report rows per group so repeated report keys also fail the test.
    select
        order_date,
        region,
        channel,
        count(*) as report_rows,
        sum(total_orders) as total_orders,
        sum(paid_orders) as paid_orders,
        sum(cancelled_orders) as cancelled_orders,
        sum(refunded_orders) as refunded_orders,
        sum(paid_revenue_usd) as paid_revenue_usd
    from {{ ref('rpt_daily_orders') }}
    group by order_date, region, channel
)
-- Keep missing or unexpected groups visible on either side of the comparison.
select order_date, region, channel
from expected
full outer join actual using (order_date, region, channel)
where expected.total_orders is null
   or actual.report_rows is null
   or actual.report_rows <> 1
   or not (expected.total_orders <=> actual.total_orders)
   or not (expected.paid_orders <=> actual.paid_orders)
   or not (expected.cancelled_orders <=> actual.cancelled_orders)
   or not (expected.refunded_orders <=> actual.refunded_orders)
   or not (expected.paid_revenue_usd <=> actual.paid_revenue_usd)
