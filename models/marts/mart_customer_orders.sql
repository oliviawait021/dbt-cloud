with customers as (

    select * from {{ ref('stg_adventure_db__customers') }}

),

orders as (

    select * from {{ ref('int_sales_orders_with_campaign') }}

),

order_lines as (

    select * from {{ ref('int_sales_order_line_items') }}

),

products as (

    select * from {{ ref('stg_adventure_db__products') }}

),

-- total orders, revenue, avg order value, first/last order date per customer
customer_order_summary as (

    select
        customer_id,
        count(sales_order_id)       as total_orders,
        sum(total_due)              as total_revenue,
        sum(total_due) / count(sales_order_id) as avg_order_value,
        min(order_date)             as first_order_date,
        max(order_date)             as last_order_date,
        max(case when is_campaign_conversion = true then 1 else 0 end) as ever_converted
    from orders
    group by customer_id

),

-- count of distinct products purchased per customer
distinct_products as (

    select
        ol.customer_id,
        count(distinct ol.product_id) as distinct_products_purchased
    from order_lines ol
    group by ol.customer_id

),

-- spend per customer per product category
category_spend as (

    select
        ol.customer_id,
        p.product_category,
        sum(ol.line_total) as category_revenue
    from order_lines ol
        inner join products p on p.product_id = ol.product_id
    group by ol.customer_id, p.product_category

),

-- top category per customer using QUALIFY + ROW_NUMBER
top_category as (

    select
        customer_id,
        product_category as top_product_category
    from category_spend
    qualify row_number() over (
        partition by customer_id
        order by category_revenue desc
    ) = 1

)

select
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email_address,
    c.city,
    c.state_province,
    c.country_region,
    cos.total_orders,
    cos.total_revenue,
    cos.avg_order_value,
    cos.first_order_date,
    cos.last_order_date,
    dp.distinct_products_purchased,
    tc.top_product_category,
    cos.ever_converted
from customers c
    left join customer_order_summary cos on cos.customer_id = c.customer_id
    left join distinct_products dp on dp.customer_id = c.customer_id
    left join top_category tc on tc.customer_id = c.customer_id