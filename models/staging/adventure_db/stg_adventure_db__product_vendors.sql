with

source as (

    select * from {{ source('adventure_db', 'product_vendor_prod_db') }}

),
measures as (
    select * from {{ ref('measures') }}
),

renamed as (

    select
        s.productid         as product_id,
        s.vendorid          as vendor_id,
        s.averageleadtime   as average_lead_time,
        s.standardprice     as standard_price,
        s.lastreceiptcost   as last_receipt_cost,
        s.lastreceiptdate   as last_receipt_date,
        s.minorderqty       as min_order_qty,
        s.maxorderqty       as max_order_qty,
        s.onorderqty        as on_order_qty,
        m.measure_name      as measurement,
        s.modifieddate      as modified_date                      
    from source s
    left join measures m
    on s.unitmeasurecode = m.measure_code

)

select * from renamed
where product_id in (
    select product_id from {{ ref('stg_adventure_db__products') }}
)
