select
    customer_segment,
    ad_strategy,
    product_category,
    count(sales_order_id)        as total_orders,
    sum(total_due)               as total_revenue,
    sum(total_due) / count(sales_order_id) as avg_order_value
from {{ ref('int_sales_orders_with_campaign') }}
group by customer_segment, ad_strategy, product_category
order by total_revenue desc