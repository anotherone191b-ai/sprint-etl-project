-- 1. Retention rate по категориям товаров
SELECT 
    COALESCE(i.item_name, 'Unknown') AS category,
    SUM(f.new_customers_count) AS new_customers,
    SUM(f.returning_customers_count) AS returning_customers,
    ROUND(100.0 * SUM(f.returning_customers_count) / NULLIF(SUM(f.new_customers_count) + SUM(f.returning_customers_count), 0), 2) AS retention_rate_percent
FROM mart.f_customer_retention f
LEFT JOIN mart.d_item i ON f.item_id = i.item_id
GROUP BY f.item_id, i.item_name
ORDER BY retention_rate_percent DESC;

-- 2. Weekly retention динамика
SELECT 
    period_id,
    SUM(new_customers_count) AS new_customers,
    SUM(returning_customers_count) AS returning_customers,
    SUM(refunded_customer_count) AS refunded_customers,
    ROUND(100.0 * SUM(returning_customers_count) / NULLIF(SUM(new_customers_count) + SUM(returning_customers_count), 0), 2) AS retention_rate
FROM mart.f_customer_retention
GROUP BY period_id
ORDER BY period_id;

-- 3. Топ категорий по удержанию
SELECT 
    f.item_id,
    COALESCE(i.item_name, 'Unknown') AS category,
    SUM(f.returning_customers_count) AS returning_customers,
    SUM(f.new_customers_count) AS new_customers,
    ROUND(100.0 * SUM(f.returning_customers_count) / NULLIF(SUM(f.new_customers_count) + SUM(f.returning_customers_count), 0), 2) AS retention_rate
FROM mart.f_customer_retention f
LEFT JOIN mart.d_item i ON f.item_id = i.item_id
GROUP BY f.item_id, i.item_name
ORDER BY retention_rate DESC
LIMIT 5;
