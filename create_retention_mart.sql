--   customer retention
CREATE TABLE IF NOT EXISTS mart.f_customer_retention (
    id SERIAL PRIMARY KEY,
    period_name VARCHAR(10),
    period_id INTEGER,
    item_id INTEGER,
    new_customers_count INTEGER,
    returning_customers_count INTEGER,
    refunded_customer_count INTEGER,
    new_customers_revenue NUMERIC,
    returning_customers_revenue NUMERIC,
    customers_refunded INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

--    
TRUNCATE mart.f_customer_retention;

INSERT INTO mart.f_customer_retention (
    period_name, period_id, item_id,
    new_customers_count, returning_customers_count, refunded_customer_count,
    new_customers_revenue, returning_customers_revenue, customers_refunded
)
WITH customer_weekly_stats AS (
    SELECT 
        EXTRACT(YEAR FROM uol.date_time)::INTEGER * 100 + 
        EXTRACT(WEEK FROM uol.date_time)::INTEGER AS period_id,
        uol.customer_id,
        uol.item_id,
        COUNT(DISTINCT uol.order_id) AS orders_count,
        SUM(COALESCE(uol.payment_amount, 0)) AS total_revenue,
        COUNT(CASE WHEN uol.status = 'refunded' THEN 1 END) AS refunded_orders,
        MAX(CASE WHEN uol.status = 'refunded' THEN 1 ELSE 0 END) AS has_refund
    FROM stage.user_order_log uol
    WHERE uol.date_time IS NOT NULL
    GROUP BY period_id, uol.customer_id, uol.item_id
)
SELECT 
    'weekly',
    period_id,
    item_id,
    COUNT(DISTINCT CASE WHEN orders_count = 1 THEN customer_id END),
    COUNT(DISTINCT CASE WHEN orders_count > 1 THEN customer_id END),
    COUNT(DISTINCT CASE WHEN has_refund = 1 THEN customer_id END),
    COALESCE(SUM(CASE WHEN orders_count = 1 THEN total_revenue END), 0),
    COALESCE(SUM(CASE WHEN orders_count > 1 THEN total_revenue END), 0),
    SUM(refunded_orders)
FROM customer_weekly_stats
GROUP BY period_id, item_id
ORDER BY period_id, item_id;
