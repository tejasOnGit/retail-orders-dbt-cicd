{{ config(enabled=(target.name == 'demo')) }}

-- Check the fixed full-data POC baseline after building the reporting view.
with report_totals as (
    select
        count(*) as reporting_rows,
        sum(total_orders) as order_count,
        sum(paid_revenue_usd) as paid_revenue_usd
    from {{ ref('rpt_daily_orders') }}
)
-- Return the actual totals when a baseline metric differs or is missing.
select reporting_rows, order_count, paid_revenue_usd
from report_totals
where reporting_rows <> 1080
   or not (order_count <=> 100000)
   or not (paid_revenue_usd <=> 22709655.00)
