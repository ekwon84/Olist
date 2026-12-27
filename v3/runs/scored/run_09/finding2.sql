-- Finding 2: late deliveries drive low review scores.
-- Unit: one row = one delivered order with a delivery date. Late = delivered after the estimated date.
-- Review score: average of review_score per order (reviews has a few orders with two reviews).
-- Low score = average 1 or 2 stars.
-- Part A: on time vs late (timestamp comparison: delivered after estimated date = late)
WITH r AS (SELECT order_id, AVG(review_score) AS score FROM reviews GROUP BY 1),
x AS (
  SELECT o.order_id, o.order_delivered_customer_date > o.order_estimated_delivery_date AS is_late, r.score
  FROM orders o JOIN r USING(order_id)
  WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
)
SELECT CASE WHEN is_late THEN 'late' ELSE 'on time or early' END AS timing,
  COUNT(*) AS orders, ROUND(AVG(score),2) AS avg_score,
  ROUND(100.0*AVG(CASE WHEN score<=2 THEN 1 ELSE 0 END),1) AS pct_low_score
FROM x GROUP BY 1 ORDER BY 1;

-- Part B: by how late, in whole days (date_diff counts calendar days, so same-day lateness falls in bucket 0)
WITH r AS (SELECT order_id, AVG(review_score) AS score FROM reviews GROUP BY 1),
x AS (
  SELECT date_diff('day', o.order_estimated_delivery_date, o.order_delivered_customer_date) AS days_late, r.score
  FROM orders o JOIN r USING(order_id)
  WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
)
SELECT CASE WHEN days_late<=0 THEN '0 on time or early' WHEN days_late<=3 THEN '1 to 3 days late'
  WHEN days_late<=7 THEN '4 to 7 days late' WHEN days_late<=14 THEN '8 to 14 days late'
  WHEN days_late<=30 THEN '15 to 30 days late' ELSE 'over 30 days late' END AS bucket,
  COUNT(*) AS orders, ROUND(AVG(score),2) AS avg_score,
  ROUND(100.0*AVG(CASE WHEN score<=2 THEN 1 ELSE 0 END),1) AS pct_low_score
FROM x GROUP BY 1 ORDER BY MIN(days_late);

-- Part C: share of all delivered orders that were late (no review filter)
SELECT COUNT(*) AS delivered_orders,
  SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) AS late_orders,
  ROUND(100.0*SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END)/COUNT(*),2) AS late_pct
FROM orders WHERE order_status='delivered' AND order_delivered_customer_date IS NOT NULL;
