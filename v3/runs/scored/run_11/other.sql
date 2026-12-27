-- Other SQL: data profile and reconciliation checks behind the brief.

-- O1. Row counts and distinct keys per table
SELECT 'orders' AS t, COUNT(*) AS rows_, COUNT(DISTINCT order_id) AS distinct_keys FROM orders
UNION ALL SELECT 'items', COUNT(*), COUNT(DISTINCT (order_id, order_item_id)) FROM items
UNION ALL SELECT 'items_distinct_rows', COUNT(*), COUNT(DISTINCT (order_id, order_item_id)) FROM (SELECT DISTINCT * FROM items)
UNION ALL SELECT 'payments', COUNT(*), COUNT(DISTINCT order_id) FROM payments
UNION ALL SELECT 'reviews', COUNT(*), COUNT(DISTINCT review_id) FROM reviews
UNION ALL SELECT 'customers', COUNT(*), COUNT(DISTINCT customer_unique_id) FROM customers
UNION ALL SELECT 'products', COUNT(*), COUNT(DISTINCT product_id) FROM products
UNION ALL SELECT 'sellers', COUNT(*), COUNT(DISTINCT seller_id) FROM sellers;

-- O2. Order status and monthly order counts (all statuses)
SELECT order_status, COUNT(*) AS orders FROM orders GROUP BY 1 ORDER BY 2 DESC;
SELECT strftime(order_purchase_timestamp, '%Y-%m') AS ym, COUNT(*) AS orders FROM orders GROUP BY 1 ORDER BY 1;

-- O3. Total late deliveries, all delivered orders (base for finding 1)
SELECT COUNT(*) AS delivered_orders,
       SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) AS late_orders,
       ROUND(100.0 * AVG(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END), 2) AS late_pct
FROM orders WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL;

-- O4. Reconcile GMV and freight by year (deduplicated, non-canceled), and Jun-Aug 2018 freight share with and without the flagged freight
WITH it AS (SELECT DISTINCT * FROM items)
SELECT strftime(o.order_purchase_timestamp, '%Y') AS y, COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(it.price), 0) AS item_gmv_brl, ROUND(SUM(it.freight_value), 0) AS freight_recorded_brl,
       ROUND(100 * SUM(it.freight_value) / SUM(it.price + it.freight_value), 2) AS freight_pct_recorded
FROM orders o JOIN it USING (order_id)
WHERE o.order_status NOT IN ('canceled', 'unavailable') AND o.order_purchase_timestamp < '2018-10-01'
GROUP BY 1 ORDER BY 1;

WITH it AS (SELECT DISTINCT * FROM items),
x AS (SELECT o.order_id, s.seller_state = 'SC' AND i_flag.n > 0 AS flagged_order,
             SUM(it.price) AS price, SUM(it.freight_value) AS fr
      FROM orders o JOIN it USING (order_id) JOIN sellers s USING (seller_id)
      LEFT JOIN (SELECT order_id, COUNT(*) AS n FROM it WHERE freight_value > 500 GROUP BY 1) i_flag USING (order_id)
      WHERE o.order_status NOT IN ('canceled', 'unavailable') AND o.order_purchase_timestamp >= '2018-06-01' AND o.order_purchase_timestamp < '2018-09-01'
      GROUP BY 1, 2),
p AS (SELECT order_id, SUM(payment_value) AS paid FROM payments GROUP BY 1)
SELECT ROUND(SUM(x.fr), 0) AS recorded_freight_brl,
       ROUND(100 * SUM(x.fr) / SUM(x.price + x.fr), 2) AS freight_pct_recorded,
       ROUND(SUM(CASE WHEN x.flagged_order THEN p.paid - x.price ELSE x.fr END), 0) AS freight_if_flagged_replaced_by_paid_minus_price,
       ROUND(100 * SUM(CASE WHEN x.flagged_order THEN p.paid - x.price ELSE x.fr END) / SUM(CASE WHEN x.flagged_order THEN p.paid ELSE x.price + x.fr END), 2) AS freight_pct_corrected_approx
FROM x JOIN p USING (order_id);
