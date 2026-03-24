-- Singular test: preferred vendors should all have a credit rating of at least 1.
-- A preferred vendor with a credit rating below 1 would indicate a data integrity
-- problem or a policy violation.

select
    vendor_id,
    name,
    credit_rating,
    preferred_vendor_status
from {{ ref('stg_adventure_db__vendors') }}
where preferred_vendor_status = true
  and credit_rating < 1
