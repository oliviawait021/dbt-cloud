-- Use the queries below to verify mart_customer_orders logic
-- 1. Row count & grain: exactly one row per customer, no nulls on PK
use database lion_db;
use schema dbt_dev;
select
    count(*)                                    as total_rows,
    count(distinct customer_id)                 as distinct_customers,
    count_if(customer_id is null)               as null_customer_ids
from mart_customer_orders;
-- ✓ total_rows should equal distinct_customers, and null_customer_ids = 0

-- 2. Spot-check aggregates against raw data for a single customer
--    Pick a customer who HAS orders (customer_id = 11000 is a safe bet in AdventureWorks)
select *
from mart_customer_orders
where customer_id = 11000;

-- Then cross-check their total_orders and total_revenue directly:
select
    count(distinct sales_order_id)  as expected_total_orders,
    sum(total_due)                  as expected_total_revenue
from int_sales_orders_with_campaign
where customer_id = 11000;
-- ✓ Both numbers should match the mart row

-- 3. Check whether the left join preserved customers without orders
select
    (select count(*) from stg_adventure_db__customers)   as total_customers,
    (select count(*) from mart_customer_orders)           as mart_rows,
    (select count(*) from mart_customer_orders where total_orders = 0) as zero_order_customers;
-- ✓ total_customers should equal mart_rows (proves the left join didn't drop anyone)
--   zero_order_customers should be 0 bercause every customer in the source has placed an order


-- 4. Sanity-check the top_product_category column
--    For any customer, their top category spend should be the highest:
select
    li.customer_id,
    p.product_category,
    sum(li.line_total) as category_spend
from int_sales_order_line_items li
join stg_adventure_db__products p on li.product_id = p.product_id
where li.customer_id = 11000
group by 1, 2
order by category_spend desc;
-- ✓ The first row's product_category should match top_product_category in the mart

--tiny edit
-- Use this final general query for your screenshot for 1.4:
select * from mart_customer_orders order by customer_id limit 10;
