{{
  config(
    materialized = 'incremental',
    )
}}

SELECT
    *
FROM {{ ref('staging') }}

{% if is_incremental() %}
    WHERE dbt_loaded_at > (SELECT COALESCE(MAX(dbt_loaded_at), '1900-01-01') FROM {{ this }})
{% endif %}