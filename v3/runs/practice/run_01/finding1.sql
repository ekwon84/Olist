-- Finding 1: late delivery vs review score (delivered orders with a review)
SELECT CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 'late' ELSE 'on time' END AS timing,
       COUNT(*) AS n,
       ROUND(AVG(r.review_score),2) AS avg_score,
       ROUND(100.0*AVG(CASE WHEN r.review_score<=2 THEN 1 ELSE 0 END),1) AS pct_1_2_star
FROM orders o JOIN reviews r USING(order_id)
WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1 ORDER BY 1;

-- Score by calendar days late
WITH d AS (
  SELECT date_diff('day', o.order_estimated_delivery_date, o.order_delivered_customer_date) AS late_days, r.review_score
  FROM orders o JOIN reviews r USING(order_id)
  WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL)
SELECT CASE WHEN late_days<=-7 THEN '1: 7+ days early' WHEN late_days<0 THEN '2: 1-6 days early'
            WHEN late_days=0 THEN '3: same day' WHEN late_days<=3 THEN '4: 1-3 days late'
            WHEN late_days<=7 THEN '5: 4-7 days late' WHEN late_days<=14 THEN '6: 8-14 days late'
            ELSE '7: 15+ days late' END AS bucket,
       COUNT(*) AS n, ROUND(AVG(review_score),2) AS avg_score,
       ROUND(100.0*AVG(CASE WHEN review_score<=2 THEN 1 ELSE 0 END),1) AS pct_1_2_star
FROM d GROUP BY 1 ORDER BY 1;
