{{
  config(
    materialized = 'ephemeral',
    )
}}

WITH ECOMMERCE AS(
SELECT 
    invoice_no,
    stock_code,
    quantity,
    invoice_date,
    unit_price,
    customer_id,
    dbt_loaded_at,
    hash_key
FROM {{ ref('silver') }}
)

SELECT * FROM ECOMMERCE