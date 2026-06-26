{{
  config(
    materialized = 'incremental',
    unique_key='hash_key'
    )
}}

WITH SILVER_CLEAN AS (
    SELECT *
    FROM {{ ref('bronze') }}
        {% if is_incremental() %}
        WHERE dbt_loaded_at >
        (
            SELECT COALESCE(MAX(dbt_loaded_at), '1900-01-01')
            FROM {{ this }}
        )
        {% endif %}

        QUALIFY ROW_NUMBER() OVER (
            PARTITION BY hash_key
            ORDER BY dbt_loaded_at DESC
        )= 1
),
FINAL_DATA AS (
    SELECT 
        INVOICE_NO,
        STOCK_CODE,
        DESCRIPTION,
        QUANTITY,
        INVOICE_DATE,
        UNIT_PRICE,
        {{multiply('QUANTITY','UNIT_PRICE',2)}} AS TOTAL_PRICE,
        customer_id,
        country,
        CASE
            WHEN TRY_TO_NUMBER(quantity) < 0 THEN 'RETURN'
            ELSE 'SALE'
        END AS transaction_type,
        dbt_loaded_at,
        hash_key
    FROM SILVER_CLEAN
    WHERE TRY_TO_NUMBER(UNIT_PRICE)>=0  
    AND customer_id IS NOT NULL AND TRIM(customer_id) <> '' 
    AND description IS NOT NULL AND TRIM(description)<>''
)
SELECT *
FROM final_data


























{# 
SELECT COUNT(*) AS TOTAL_COUNT
FROM(
    SELECT *,
        CASE
            WHEN TRY_TO_NUMBER(quantity) < 0 THEN 'RETURN'
            ELSE 'SALE'
        END AS transaction_type

    FROM SILVER_CLEAN
) WHERE TRY_TO_NUMBER(UNIT_PRICE)>=0 #}