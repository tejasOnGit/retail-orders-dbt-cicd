-- Standardise the seed fields for downstream reporting models.
-- Use fixed-precision decimals so revenue is calculated to the cent.
select
    cast(order_id as bigint) as order_id,
    cast(order_date as date) as order_date,
    trim(region) as region,
    trim(channel) as channel,
    lower(trim(order_status)) as order_status,
    cast(amount_usd as decimal(12, 2)) as amount_usd
{# Use the fast fixture by default and the full Delta source for showcase runs. #}
{% if var('use_orders_seed', true) %}
from {{ ref('orders') }}
{% else %}
from {{ source('retail_demo', 'orders_full') }}
{% endif %}
