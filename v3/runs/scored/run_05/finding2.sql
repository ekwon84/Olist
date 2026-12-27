-- Finding 2: delivery failures concentrate on the SP-to-RJ lane and on distant states
-- Lane level (seller state -> customer state), delivered orders, lanes with at least 1,000 orders
SELECT s.seller_state, c.customer_state, COUNT(DISTINCT o.order_id) AS orders,
       ROUND(100.0 * AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END), 1) AS late_pct,
       ROUND(AVG(date_diff('day', o.order_purchase_timestamp, o.order_delivered_customer_date)), 1) AS avg_days_to_deliver
FROM orders o
JOIN customers c USING (customer_id)
JOIN items i USING (order_id)
JOIN sellers s USING (seller_id)
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1, 2
HAVING COUNT(DISTINCT o.order_id) >= 1000
ORDER BY orders DESC;

-- Customer state level: late rate and share of orders
SELECT c.customer_state AS state, COUNT(*) AS orders,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_orders,
       ROUND(100.0 * AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END), 1) AS late_pct,
       ROUND(AVG(date_diff('day', o.order_purchase_timestamp, o.order_delivered_customer_date)), 1) AS avg_days_to_deliver
FROM orders o JOIN customers c USING (customer_id)
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1 ORDER BY orders DESC;

-- Rio de Janeiro customers by month: late rate (peak and recovery)
SELECT strftime(o.order_purchase_timestamp, '%Y-%m') AS ym, COUNT(*) AS orders,
       ROUND(100.0 * AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END), 1) AS late_pct
FROM orders o JOIN customers c USING (customer_id)
WHERE c.customer_state = 'RJ' AND o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2017-10-01' AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY ym ORDER BY ym;
