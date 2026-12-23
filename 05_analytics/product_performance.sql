/*
Purpose: Compare product categories and rank products within each category.
The source Gold product dimension contains current products only; results
should not be interpreted as historical product-category performance.
Run after the Gold views have been created and populated.
*/

-- Category and subcategory performance.
SELECT
    COALESCE(category, N'Uncategorized') AS category,
    COALESCE(subcategory, N'Uncategorized') AS subcategory,
    COUNT(DISTINCT product_key) AS product_count,
    COUNT(DISTINCT order_number) AS order_count,
    SUM(quantity) AS units_sold,
    SUM(sales_amount) AS sales_amount
FROM gold.fact_sales AS f
LEFT JOIN gold.dim_products AS p
    ON f.product_key = p.product_key
GROUP BY
    COALESCE(category, N'Uncategorized'),
    COALESCE(subcategory, N'Uncategorized')
ORDER BY sales_amount DESC;

-- Top five product ranks within each category; ties at rank five are included.
WITH product_sales AS (
    SELECT
        COALESCE(p.category, N'Uncategorized') AS category,
        COALESCE(p.product_name, N'Unmatched product') AS product_name,
        COUNT(DISTINCT f.order_number) AS order_count,
        SUM(f.quantity) AS units_sold,
        SUM(f.sales_amount) AS sales_amount
    FROM gold.fact_sales AS f
    LEFT JOIN gold.dim_products AS p
        ON f.product_key = p.product_key
    GROUP BY
        COALESCE(p.category, N'Uncategorized'),
        COALESCE(p.product_name, N'Unmatched product')
),
ranked_products AS (
    SELECT
        category,
        product_name,
        order_count,
        units_sold,
        sales_amount,
        DENSE_RANK() OVER (
            PARTITION BY category
            ORDER BY sales_amount DESC
        ) AS sales_rank
    FROM product_sales
)
SELECT
    category,
    product_name,
    order_count,
    units_sold,
    sales_amount,
    sales_rank
FROM ranked_products
WHERE sales_rank <= 5
ORDER BY category, sales_rank, product_name;
