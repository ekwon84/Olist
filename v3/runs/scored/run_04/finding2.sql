-- Finding 2: late deliveries concentrated in Rio de Janeiro (customer state), with month-level spikes
WITH d AS (
  SELECT o.order_id, o.order_purchase_timestamp, c.customer_state AS st,
         o.order_delivered_customer_date > o.order_estimated_delivery_date AS is_late
  FROM orders o JOIN customers c USING (customer_id)
  WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL)
SELECT CASE WHEN st = 'RJ' THEN 'RJ' ELSE 'rest of Brazil' END AS region,
       COUNT(*) AS delivered_orders,
       SUM(is_late::INT) AS late_orders,
       ROUND(100.0 * AVG(is_late::INT), 1) AS late_pct,
       ROUND(100.0 * SUM(is_late::INT) / SUM(SUM(is_late::INT)) OVER (), 1) AS share_of_all_late_pct
FROM d GROUP BY 1 ORDER BY late_pct DESC;

-- RJ late rate by purchase month vs rest of Brazil
WITH d AS (
  SELECT strftime(o.order_purchase_timestamp, '%Y-%m') AS m, c.customer_state AS st,
         o.order_delivered_customer_date > o.order_estimated_delivery_date AS is_late
  FROM orders o JOIN customers c USING (customer_id)
  WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL)
SELECT m,
       COUNT(*) FILTER (WHERE st = 'RJ') AS rj_orders,
       ROUND(100.0 * AVG(is_late::INT) FILTER (WHERE st = 'RJ'), 1) AS rj_late_pct,
       ROUND(100.0 * AVG(is_late::INT) FILTER (WHERE st <> 'RJ'), 1) AS rest_late_pct
FROM d GROUP BY m ORDER BY m;

-- Does the seller's state matter? Late rate by seller state, split by whether the customer is in RJ (order level)
WITH ord AS (
  SELECT o.order_id, c.customer_state AS cst, s.seller_state AS sst,
         o.order_delivered_customer_date > o.order_estimated_delivery_date AS is_late
  FROM orders o
  JOIN customers c USING (customer_id)
  JOIN (SELECT DISTINCT order_id, seller_id FROM items) it USING (order_id)
  JOIN sellers s USING (seller_id)
  WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL)
SELECT sst AS seller_state,
       COUNT(*) FILTER (WHERE cst = 'RJ') AS to_rj_orders,
       ROUND(100.0 * AVG(is_late::INT) FILTER (WHERE cst = 'RJ'), 1) AS to_rj_late_pct,
       COUNT(*) FILTER (WHERE cst <> 'RJ') AS to_other_orders,
       ROUND(100.0 * AVG(is_late::INT) FILTER (WHERE cst <> 'RJ'), 1) AS to_other_late_pct
FROM ord
WHERE sst IN ('SP', 'MG', 'PR', 'RJ')
GROUP BY sst ORDER BY sst;
