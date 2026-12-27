-- Finding 2: Rio de Janeiro customers receive late deliveries far more often than other states
-- Population: delivered orders with a delivered date, purchased 2017-01-01 to 2018-08-31.
-- Late = delivered after estimated date. Customer state = delivery destination.
-- Query A: late rate by customer state (top states by late rate, with volume)
SELECT c.customer_state, COUNT(*) orders,
  ROUND(100.0 * AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END), 1) late_pct,
  COUNT(*) FILTER (WHERE o.order_delivered_customer_date > o.order_estimated_delivery_date) late_orders
FROM orders o JOIN customers c USING (customer_id)
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY 1 HAVING COUNT(*) >= 300 ORDER BY late_pct DESC LIMIT 10;

-- Query B: Rio de Janeiro share of all late orders
SELECT (c.customer_state = 'RJ') AS is_rj, COUNT(*) late_orders,
  ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) share_of_late_pct
FROM orders o JOIN customers c USING (customer_id)
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date > o.order_estimated_delivery_date
  AND o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY 1 ORDER BY 1;

-- Query C: RJ late rate by purchase quarter vs all other states
SELECT strftime(o.order_purchase_timestamp, '%Y-Q') || CAST(QUARTER(o.order_purchase_timestamp) AS VARCHAR) AS quarter,
  ROUND(100.0 * AVG(CASE WHEN c.customer_state = 'RJ' AND o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 WHEN c.customer_state = 'RJ' THEN 0 END), 1) rj_late_pct,
  ROUND(100.0 * AVG(CASE WHEN c.customer_state <> 'RJ' AND o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 WHEN c.customer_state <> 'RJ' THEN 0 END), 1) other_late_pct,
  COUNT(*) FILTER (WHERE c.customer_state = 'RJ') rj_orders
FROM orders o JOIN customers c USING (customer_id)
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY 1 ORDER BY 1;

-- Query D: RJ late rate by seller state (is the cause the seller region?)
WITH it AS (SELECT DISTINCT * FROM items)
SELECT s.seller_state, COUNT(DISTINCT o.order_id) orders,
  ROUND(100.0 * AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END), 1) late_pct
FROM orders o JOIN customers c USING (customer_id) JOIN it USING (order_id) JOIN sellers s USING (seller_id)
WHERE c.customer_state = 'RJ' AND o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY 1 HAVING COUNT(DISTINCT o.order_id) >= 100 ORDER BY orders DESC;

-- Query E: RJ late rate by purchase month
SELECT strftime(o.order_purchase_timestamp, '%Y-%m') ym, COUNT(*) orders,
  ROUND(100.0 * AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END), 1) rj_late_pct
FROM orders o JOIN customers c USING (customer_id)
WHERE c.customer_state = 'RJ' AND o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY 1 ORDER BY 1;

-- Query F: overall late rate, RJ vs all other states (scope as above)
SELECT (c.customer_state = 'RJ') AS is_rj, COUNT(*) delivered_orders,
  COUNT(*) FILTER (WHERE o.order_delivered_customer_date > o.order_estimated_delivery_date) late_orders,
  ROUND(100.0 * COUNT(*) FILTER (WHERE o.order_delivered_customer_date > o.order_estimated_delivery_date) / COUNT(*), 1) late_pct
FROM orders o JOIN customers c USING (customer_id)
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY 1 ORDER BY 1;
