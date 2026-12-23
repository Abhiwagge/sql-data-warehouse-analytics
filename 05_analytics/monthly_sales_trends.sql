/*
Purpose: Summarize orders, units, and sales by calendar month, with a running
sales total and change from the prior month present in the result.
Run after the Gold views have been created and populated.
*/
WITH monthly_sales AS (
    SELECT
        DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1) AS sales_month,
        COUNT(DISTINCT order_number) AS order_count,
        SUM(quantity) AS units_sold,
        CAST(SUM(sales_amount) AS DECIMAL(19, 2)) AS sales_amount
    FROM gold.fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1)
),
with_prior_month AS (
    SELECT
        sales_month,
        order_count,
        units_sold,
        sales_amount,
        LAG(sales_amount) OVER (ORDER BY sales_month) AS prior_sales_amount
    FROM monthly_sales
)
SELECT
    sales_month,
    order_count,
    units_sold,
    sales_amount,
    CAST(
        100.0 * (sales_amount - prior_sales_amount)
        / NULLIF(prior_sales_amount, 0)
        AS DECIMAL(9, 2)
    ) AS change_from_prior_observed_month_pct,
    SUM(sales_amount) OVER (
        ORDER BY sales_month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_sales_amount
FROM with_prior_month
ORDER BY sales_month;
