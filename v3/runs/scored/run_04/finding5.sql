-- Finding 5: order status mix, open orders that look stuck, and cancellations/unavailable
SELECT order_status,
       COUNT(*) AS orders,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_orders,
       MIN(order_purchase_timestamp) AS earliest_purchase,
       MAX(order_purchase_timestamp) AS latest_purchase
FROM orders
GROUP BY order_status
ORDER BY orders DESC;

-- Open orders (shipped/invoiced/processing): distinct orders and goods+freight value,
-- split by whether they were bought more than 90 days before the last purchase in the data
WITH mx AS (SELECT MAX(order_purchase_timestamp) AS last_ts FROM orders)
SELECT o.order_status,
       COUNT(DISTINCT o.order_id) AS open_orders,
       COUNT(DISTINCT o.order_id) FILTER (WHERE o.order_purchase_timestamp < mx.last_ts - INTERVAL 90 DAY) AS older_than_90d,
       ROUND(SUM(i.price + i.freight_value), 0) AS value_brl
FROM orders o
CROSS JOIN mx
JOIN items i USING (order_id)
WHERE o.order_status IN ('shipped', 'invoiced', 'processing')
GROUP BY o.order_status
ORDER BY open_orders DESC;

-- Canceled and unavailable orders: distinct orders (from orders table) and value where item rows exist
SELECT o.order_status,
       COUNT(DISTINCT o.order_id) AS orders_all,
       COUNT(DISTINCT i.order_id) AS orders_with_item_rows,
       ROUND(COALESCE(SUM(i.price + i.freight_value), 0), 0) AS value_brl
FROM orders o LEFT JOIN items i USING (order_id)
WHERE o.order_status IN ('canceled', 'unavailable')
GROUP BY 1
ORDER BY 1;
