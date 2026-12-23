/*
Purpose: Build a customer-level recency, frequency, and monetary summary with
quartile scores. The reference date is the latest non-null order date in the
loaded fact data, so recency reflects this dataset rather than today's date.
Run after the Gold views have been created and populated.
*/
WITH customer_activity AS (
    SELECT
        customer_key,
        MAX(order_date) AS last_order_date,
        COUNT(DISTINCT order_number) AS order_count,
        SUM(sales_amount) AS lifetime_sales_amount
    FROM gold.fact_sales
    WHERE customer_key IS NOT NULL
    GROUP BY customer_key
    HAVING MAX(order_date) IS NOT NULL
),
reference_date AS (
    SELECT MAX(order_date) AS latest_order_date
    FROM gold.fact_sales
    WHERE order_date IS NOT NULL
),
customer_metrics AS (
    SELECT
        a.customer_key,
        c.customer_id,
        c.first_name,
        c.last_name,
        DATEDIFF(DAY, a.last_order_date, r.latest_order_date) AS recency_days,
        a.order_count,
        a.lifetime_sales_amount
    FROM customer_activity AS a
    CROSS JOIN reference_date AS r
    LEFT JOIN gold.dim_customers AS c
        ON a.customer_key = c.customer_key
),
scored_customers AS (
    SELECT
        customer_key,
        customer_id,
        first_name,
        last_name,
        recency_days,
        order_count,
        lifetime_sales_amount,
        5 - NTILE(4) OVER (ORDER BY recency_days ASC, customer_key) AS recency_score,
        5 - NTILE(4) OVER (ORDER BY order_count DESC, customer_key) AS frequency_score,
        5 - NTILE(4) OVER (ORDER BY lifetime_sales_amount DESC, customer_key) AS monetary_score
    FROM customer_metrics
)
SELECT
    customer_key,
    customer_id,
    first_name,
    last_name,
    recency_days,
    order_count,
    lifetime_sales_amount,
    recency_score,
    frequency_score,
    monetary_score,
    CONCAT(recency_score, frequency_score, monetary_score) AS rfm_score
FROM scored_customers
ORDER BY monetary_score DESC, frequency_score DESC, recency_score DESC;
