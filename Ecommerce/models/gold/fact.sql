{{
  config(
    materialized = 'incremental',
    unique_key = 'hash_key'
    )
}}

WITH FACT AS (
    SELECT
        DESCRIPTION,
        COUNTRY,
    FROM {{ ref('silver') }}
)
SELECT * FROM FACT