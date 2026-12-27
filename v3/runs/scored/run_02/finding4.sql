-- Finding 4: very few customers come back to buy again
-- Customer = customer_unique_id (one person across several customer_id values).
-- Query A: repeat rate over the whole delivered history
WITH per_cust AS (
  SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) n_orders
  FROM orders o JOIN customers c USING (customer_id)
  WHERE o.order_status = 'delivered'
  GROUP BY 1)
SELECT COUNT(*) customers, COUNT(*) FILTER (WHERE n_orders > 1) repeat_customers,
  ROUND(100.0 * COUNT(*) FILTER (WHERE n_orders > 1) / COUNT(*), 2) repeat_pct,
  ROUND(AVG(n_orders), 3) avg_orders_per_customer
FROM per_cust;

-- Query B: cohort test. Customers whose first order was Jan-Jun 2017 (scope), share with a second order within 365 days of the first
WITH first_orders AS (
  SELECT c.customer_unique_id, MIN(o.order_purchase_timestamp) first_ts
  FROM orders o JOIN customers c USING (customer_id)
  WHERE o.order_status NOT IN ('canceled', 'unavailable')
  GROUP BY 1),
cohort AS (SELECT * FROM first_orders WHERE first_ts >= '2017-01-01' AND first_ts < '2017-07-01'),
later AS (
  SELECT c.customer_unique_id, o.order_purchase_timestamp ts
  FROM orders o JOIN customers c USING (customer_id)
  WHERE o.order_status NOT IN ('canceled', 'unavailable'))
SELECT COUNT(*) cohort_customers,
  COUNT(*) FILTER (WHERE EXISTS (
    SELECT 1 FROM later l WHERE l.customer_unique_id = cohort.customer_unique_id
      AND l.ts > cohort.first_ts AND l.ts <= cohort.first_ts + INTERVAL 365 DAY)) returned_within_365d,
  ROUND(100.0 * COUNT(*) FILTER (WHERE EXISTS (
    SELECT 1 FROM later l WHERE l.customer_unique_id = cohort.customer_unique_id
      AND l.ts > cohort.first_ts AND l.ts <= cohort.first_ts + INTERVAL 365 DAY)) / COUNT(*), 2) returned_pct
FROM cohort;

-- Query C: repeat share by customer state (delivered customers, top states by volume)
WITH per_cust AS (
  SELECT c.customer_unique_id, MAX(c.customer_state) state, COUNT(DISTINCT o.order_id) n_orders
  FROM orders o JOIN customers c USING (customer_id)
  WHERE o.order_status = 'delivered'
  GROUP BY 1)
SELECT state, COUNT(*) customers, ROUND(100.0 * AVG(CASE WHEN n_orders > 1 THEN 1 ELSE 0 END), 2) repeat_pct
FROM per_cust GROUP BY 1 HAVING COUNT(*) >= 1000 ORDER BY customers DESC;

-- Query D: does a late first order go with fewer repeat purchases?
-- Cohort: first order (by purchase time) Jan-Jun 2017, delivered. Late = delivered after estimated date.
WITH firsts AS (
  SELECT c.customer_unique_id, o.order_id, o.order_purchase_timestamp ts,
    (o.order_delivered_customer_date > o.order_estimated_delivery_date) late,
    ROW_NUMBER() OVER (PARTITION BY c.customer_unique_id ORDER BY o.order_purchase_timestamp, o.order_id) rn
  FROM orders o JOIN customers c USING (customer_id)
  WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL),
f AS (SELECT * FROM firsts WHERE rn = 1 AND ts >= '2017-01-01' AND ts < '2017-07-01'),
nxt AS (
  SELECT c.customer_unique_id, o.order_purchase_timestamp ts
  FROM orders o JOIN customers c USING (customer_id)
  WHERE o.order_status NOT IN ('canceled', 'unavailable'))
SELECT f.late AS first_order_late, COUNT(*) customers,
  ROUND(100.0 * AVG(CASE WHEN EXISTS (SELECT 1 FROM nxt n WHERE n.customer_unique_id = f.customer_unique_id
      AND n.ts > f.ts AND n.ts <= f.ts + INTERVAL 365 DAY) THEN 1 ELSE 0 END), 2) returned_within_365d_pct
FROM f GROUP BY 1 ORDER BY 1;
