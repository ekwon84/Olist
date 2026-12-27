-- Finding 1: late delivery vs review score (order-level, reviews averaged per order)
WITH o AS (
  SELECT order_id,
         CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 'late' ELSE 'on_time' END AS timing
  FROM orders
  WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL),
r AS (SELECT order_id, AVG(review_score) AS sc FROM reviews GROUP BY order_id)
SELECT o.timing,
       COUNT(*) AS delivered_orders,
       COUNT(r.sc) AS reviewed_orders,
       ROUND(AVG(r.sc), 2) AS avg_review_score,
       ROUND(100.0 * COUNT(*) FILTER (WHERE r.sc <= 2) / COUNT(r.sc), 1) AS pct_1_or_2_star,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_delivered
FROM o LEFT JOIN r USING (order_id)
GROUP BY o.timing
ORDER BY o.timing;
