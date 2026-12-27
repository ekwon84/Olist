-- Finding 1: late delivery drives poor reviews (delivered orders with a review)
WITH d AS (
  SELECT o.order_id,
         (o.order_delivered_customer_date > o.order_estimated_delivery_date) AS is_late,
         DATE_DIFF('day', o.order_estimated_delivery_date, o.order_delivered_customer_date) AS days_vs_estimate,
         r.review_score
  FROM orders o JOIN reviews r USING (order_id)
  WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
)
SELECT CASE WHEN is_late THEN 'late' ELSE 'on time' END AS timing,
       COUNT(*) AS reviewed_orders,
       ROUND(AVG(review_score), 2) AS avg_score,
       ROUND(100.0 * AVG(CASE WHEN review_score <= 2 THEN 1 ELSE 0 END), 1) AS pct_1_or_2_star,
       ROUND(100.0 * AVG(CASE WHEN is_late THEN 1 ELSE 0 END), 1) AS pct_of_orders_late
FROM d GROUP BY 1 ORDER BY 1;

-- delay buckets
WITH d AS (
  SELECT DATE_DIFF('day', o.order_estimated_delivery_date, o.order_delivered_customer_date) AS days_vs_estimate,
         r.review_score
  FROM orders o JOIN reviews r USING (order_id)
  WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
)
SELECT CASE WHEN days_vs_estimate <= 0 THEN '0 on time or early'
            WHEN days_vs_estimate <= 7 THEN '1-7 days late'
            WHEN days_vs_estimate <= 14 THEN '8-14 days late'
            WHEN days_vs_estimate <= 30 THEN '15-30 days late'
            ELSE '30+ days late' END AS bucket,
       COUNT(*) AS n,
       ROUND(AVG(review_score), 2) AS avg_score,
       ROUND(100.0 * AVG(CASE WHEN review_score <= 2 THEN 1 ELSE 0 END), 1) AS pct_1_or_2_star
FROM d GROUP BY 1 ORDER BY 1;
