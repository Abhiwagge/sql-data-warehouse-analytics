/*
Purpose: Compare quarterly sales mix across complete calendar years.
Only years with at least one dated sale in every month are included.
Run after the Gold views have been created and populated.
*/
WITH monthly_sales AS (
    SELECT
        DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1) AS sales_month,
        CAST(SUM(sales_amount) AS DECIMAL(19, 2)) AS sales_amount
    FROM gold.fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1)
),
complete_years AS (
    SELECT YEAR(sales_month) AS sales_year
    FROM monthly_sales
    GROUP BY YEAR(sales_month)
    HAVING COUNT(DISTINCT MONTH(sales_month)) = 12
),
quarterly_sales AS (
    SELECT
        YEAR(m.sales_month) AS sales_year,
        DATEPART(QUARTER, m.sales_month) AS sales_quarter,
        SUM(m.sales_amount) AS sales_amount
    FROM monthly_sales AS m
    INNER JOIN complete_years AS y
        ON YEAR(m.sales_month) = y.sales_year
    GROUP BY
        YEAR(m.sales_month),
        DATEPART(QUARTER, m.sales_month)
),
annual_sales AS (
    SELECT
        sales_year,
        SUM(sales_amount) AS sales_amount
    FROM quarterly_sales
    GROUP BY sales_year
)
SELECT
    q.sales_year,
    q.sales_quarter,
    q.sales_amount AS quarterly_sales_amount,
    a.sales_amount AS annual_sales_amount,
    CAST(100.0 * q.sales_amount / NULLIF(a.sales_amount, 0) AS DECIMAL(5, 2))
        AS quarterly_sales_share_pct,
    CAST(
        100.0 * q.sales_amount / NULLIF(a.sales_amount, 0) - 25.0
        AS DECIMAL(5, 2)
    ) AS percentage_points_from_even_quarter_share
FROM quarterly_sales AS q
INNER JOIN annual_sales AS a
    ON q.sales_year = a.sales_year
ORDER BY q.sales_year, q.sales_quarter;
