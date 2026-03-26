select
    sales_order_id,
    sub_total,
    tax_amt,
    freight,
    total_due,
    (sub_total + tax_amt + freight) as expected_total
from {{ ref('stg_ecom__sales_orders') }}
where abs(total_due - (sub_total + tax_amt + freight)) > 0.01