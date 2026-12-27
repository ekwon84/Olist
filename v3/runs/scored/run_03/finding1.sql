-- Finding 1: late delivery drives low review scores
-- Review score by delivery timing for delivered orders
WITH d AS (
  SELECT o.order_id,
         o.order_delivered_customer_date > o.order_estimated_delivery_date AS is_late,
         date_diff('day', o.order_estimated_delivery_date, o.order_delivered_customer_date) AS days_vs_estimate
  FROM orders o
  WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
)
SELECT d.is_late,
       COUNT(*) AS orders_with_review,
       ROUND(AVG(r.review_score),2) AS avg_score,
       ROUND(100.0*AVG(CASE WHEN r.review_score<=2 THEN 1 ELSE 0 END),2) AS pct_1_2_stars
FROM d JOIN reviews r ON r.order_id = d.order_id
GROUP BY 1 ORDER BY 1;
-- Review score by how many days late (delivered orders)
SELECT CASE
         WHEN date_diff('day', o.order_estimated_delivery_date, o.order_delivered_customer_date) <= 0 THEN '0 on time or early'
         WHEN date_diff('day', o.order_estimated_delivery_date, o.order_delivered_customer_date) <= 7 THEN '1 to 7 days late'
         WHEN date_diff('day', o.order_estimated_delivery_date, o.order_delivered_customer_date) <= 14 THEN '8 to 14 days late'
         ELSE '15+ days late' END AS bucket,
       COUNT(*) AS n,
       ROUND(AVG(r.review_score),2) AS avg_score,
       ROUND(100.0*AVG(CASE WHEN r.review_score<=2 THEN 1 ELSE 0 END),2) AS pct_1_2_stars
FROM orders o JOIN reviews r ON r.order_id=o.order_id
WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1 ORDER BY MIN(date_diff('day', o.order_estimated_delivery_date, o.order_delivered_customer_date));
-- Monthly orders, late rate and average review score
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') AS month,
       COUNT(*) AS orders,
       ROUND(100.0*AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END),2) AS late_pct,
       ROUND(AVG(r.review_score),2) AS avg_review
FROM orders o LEFT JOIN reviews r ON r.order_id=o.order_id
WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1 ORDER BY 1;
