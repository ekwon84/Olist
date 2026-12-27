-- Data checks and supporting queries

-- row counts and key uniqueness
SELECT 'orders' t, COUNT(*) n, COUNT(DISTINCT order_id) distinct_keys FROM orders
UNION ALL SELECT 'customers', COUNT(*), COUNT(DISTINCT customer_id) FROM customers
UNION ALL SELECT 'items', COUNT(*), COUNT(DISTINCT order_id) FROM items
UNION ALL SELECT 'payments', COUNT(*), COUNT(DISTINCT order_id) FROM payments
UNION ALL SELECT 'reviews', COUNT(*), COUNT(DISTINCT order_id) FROM reviews
UNION ALL SELECT 'products', COUNT(*), COUNT(DISTINCT product_id) FROM products
UNION ALL SELECT 'sellers', COUNT(*), COUNT(DISTINCT seller_id) FROM sellers
UNION ALL SELECT 'categories', COUNT(*), COUNT(DISTINCT product_category_name) FROM categories;

-- items: exact duplicate rows
SELECT COUNT(*) AS total_rows, (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM items)) AS distinct_rows FROM items;

-- items: freight outliers (>= 1000 BRL) on deduplicated rows
WITH it AS (SELECT DISTINCT * FROM items)
SELECT strftime(o.order_purchase_timestamp, '%Y-%m') AS ym,
       COUNT(*) AS items,
       SUM(CASE WHEN it.freight_value >= 1000 THEN 1 ELSE 0 END) AS freight_ge_1000
FROM it JOIN orders o USING (order_id)
WHERE o.order_purchase_timestamp >= '2018-05-01'
GROUP BY 1 ORDER BY 1;

-- order status mix
SELECT order_status, COUNT(*) FROM orders GROUP BY 1 ORDER BY 2 DESC;

-- date range
SELECT MIN(order_purchase_timestamp), MAX(order_purchase_timestamp) FROM orders;

-- payments: installment buckets and payment type mix
WITH op AS (SELECT order_id, MAX(payment_installments) AS inst, SUM(payment_value) AS paid FROM payments GROUP BY 1)
SELECT CASE WHEN inst <= 1 THEN '1 installment' WHEN inst <= 3 THEN '2-3' WHEN inst <= 6 THEN '4-6' ELSE '7+' END AS bucket,
       COUNT(*) AS orders, ROUND(AVG(paid), 2) AS avg_paid_brl
FROM op GROUP BY 1 ORDER BY 1;
SELECT payment_type, COUNT(DISTINCT order_id) AS orders,
       ROUND(100.0 * SUM(payment_value) / SUM(SUM(payment_value)) OVER (), 1) AS pct_value
FROM payments GROUP BY 1 ORDER BY 2 DESC;

-- seller concentration (deduplicated item GMV)
WITH it AS (SELECT DISTINCT * FROM items), s AS (SELECT seller_id, SUM(price) AS gmv FROM it GROUP BY 1)
SELECT COUNT(*) AS sellers,
       ROUND(100.0 * SUM(CASE WHEN rk <= 10 THEN gmv END) / SUM(gmv), 1) AS top10_pct_gmv,
       ROUND(100.0 * SUM(CASE WHEN rk <= 100 THEN gmv END) / SUM(gmv), 1) AS top100_pct_gmv
FROM (SELECT gmv, ROW_NUMBER() OVER (ORDER BY gmv DESC) AS rk FROM s);

-- cancellations by month (to test whether the mid-2018 dip is cancellation-driven)
SELECT strftime(order_purchase_timestamp, '%Y-%m') AS ym, COUNT(*) AS n,
       ROUND(100.0 * AVG(CASE WHEN order_status IN ('canceled', 'unavailable') THEN 1 ELSE 0 END), 2) AS pct_canceled_or_unavailable
FROM orders WHERE order_purchase_timestamp >= '2017-09-01' GROUP BY 1 ORDER BY 1;
