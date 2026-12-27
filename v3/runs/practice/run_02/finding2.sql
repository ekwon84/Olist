-- Finding 2: Rio de Janeiro customers receive a disproportionate share of late deliveries
WITH d AS (
  SELECT c.customer_state AS st,
         (o.order_delivered_customer_date > o.order_estimated_delivery_date) AS is_late
  FROM orders o JOIN customers c USING (customer_id)
  WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
)
SELECT CASE WHEN st = 'RJ' THEN 'RJ' ELSE 'all other states' END AS customer_group,
       COUNT(*) AS delivered_orders,
       SUM(CASE WHEN is_late THEN 1 ELSE 0 END) AS late_orders,
       ROUND(100.0 * AVG(CASE WHEN is_late THEN 1 ELSE 0 END), 1) AS pct_late,
       ROUND(100.0 * SUM(CASE WHEN is_late THEN 1 ELSE 0 END) / SUM(SUM(CASE WHEN is_late THEN 1 ELSE 0 END)) OVER (), 1) AS pct_of_all_late_orders
FROM d GROUP BY 1 ORDER BY 1;

-- state comparison (states with more than 1,000 delivered orders)
WITH d AS (
  SELECT c.customer_state AS st,
         (o.order_delivered_customer_date > o.order_estimated_delivery_date) AS is_late
  FROM orders o JOIN customers c USING (customer_id)
  WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
)
SELECT st, COUNT(*) AS delivered_orders,
       ROUND(100.0 * AVG(CASE WHEN is_late THEN 1 ELSE 0 END), 1) AS pct_late
FROM d GROUP BY 1 HAVING COUNT(*) > 1000 ORDER BY pct_late DESC;

-- RJ lateness by month of purchase
SELECT strftime(o.order_purchase_timestamp, '%Y-%m') AS ym, COUNT(*) AS n,
       ROUND(100.0 * AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END), 1) AS pct_late
FROM orders o JOIN customers c USING (customer_id)
WHERE c.customer_state = 'RJ' AND o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1 ORDER BY 1;

-- RJ-bound orders from SP sellers vs SP sellers overall (seller-side comparison)
SELECT s.seller_state, c.customer_state = 'RJ' AS to_rj, COUNT(DISTINCT o.order_id) AS n,
       ROUND(100.0 * AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END), 1) AS pct_late
FROM orders o JOIN customers c USING (customer_id)
JOIN (SELECT DISTINCT order_id, seller_id FROM items) i USING (order_id)
JOIN sellers s USING (seller_id)
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL AND s.seller_state = 'SP'
GROUP BY 1, 2 ORDER BY 2;
