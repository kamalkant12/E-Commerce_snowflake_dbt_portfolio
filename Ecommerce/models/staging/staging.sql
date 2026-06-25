SELECT
    *,
    CURRENT_TIMESTAMP() AS dbt_loaded_at,
    MD5(
        COALESCE(invoice_no,'') ||
        COALESCE(stock_code,'') ||
        COALESCE(customer_id,'')
    ) AS hash_key
FROM STAGING_ECOMMERCE