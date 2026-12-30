SELECT
    s.customer_id,
    c.customer_name,
    s.sale_day,
    s.amount,
    SUM(s.amount) OVER (
        PARTITION BY s.customer_id
        ORDER BY s.sale_day
    ) AS cumulative_sales
FROM cum_sales s
LEFT JOIN cum_customers c
    ON s.customer_id = c.customer_id
ORDER BY
    s.customer_id ASC,
    s.sale_day ASC;
