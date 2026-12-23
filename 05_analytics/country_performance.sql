/*
Purpose: Summarize orders and sales by customer country. A LEFT JOIN preserves
fact rows without a matched customer; those rows appear under "Unknown country".
The average order amount is total sales divided by distinct order numbers.
Run after the Gold views have been created and populated.
*/
SELECT
    CASE
        WHEN c.customer_key IS NULL THEN N'Unknown country'
        WHEN c.country IS NULL OR NULLIF(TRIM(c.country), N'') IS NULL THEN N'Unknown country'
        WHEN LOWER(TRIM(c.country)) = N'n/a' THEN N'Unknown country'
        ELSE TRIM(c.country)
    END AS country,
    COUNT(DISTINCT f.order_number) AS order_count,
    COUNT(DISTINCT f.customer_key) AS customer_count,
    SUM(f.quantity) AS units_sold,
    SUM(f.sales_amount) AS sales_amount,
    CAST(
        SUM(CAST(f.sales_amount AS DECIMAL(19, 2)))
        / NULLIF(COUNT(DISTINCT f.order_number), 0)
        AS DECIMAL(19, 2)
    ) AS average_sales_per_order
FROM gold.fact_sales AS f
LEFT JOIN gold.dim_customers AS c
    ON f.customer_key = c.customer_key
GROUP BY
    CASE
        WHEN c.customer_key IS NULL THEN N'Unknown country'
        WHEN c.country IS NULL OR NULLIF(TRIM(c.country), N'') IS NULL THEN N'Unknown country'
        WHEN LOWER(TRIM(c.country)) = N'n/a' THEN N'Unknown country'
        ELSE TRIM(c.country)
    END
ORDER BY sales_amount DESC;
