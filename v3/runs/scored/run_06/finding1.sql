-- Finding 1: late delivery drives low review scores.
-- Unit: delivered order with a delivered date. Score = mean review score per order (orders can have several reviews).
-- Late = delivered date after estimated date. Lateness buckets in days.
WITH d AS (
  SELECT order_id, order_purchase_timestamp, order_delivered_customer_date dl, order_estimated_delivery_date es,
         date_diff('day', order_estimated_delivery_date, order_delivered_customer_date) dd
  FROM orders WHERE order_status='delivered' AND order_delivered_customer_date IS NOT NULL),
r AS (SELECT order_id, AVG(review_score) score FROM reviews GROUP BY 1)
-- 1a: on time vs late
SELECT CASE WHEN dl>es THEN 'late' ELSE 'on_time' END timing, COUNT(*) orders,
  ROUND(AVG(r.score),2) avg_score, ROUND(AVG(CASE WHEN r.score<=2 THEN 1.0 ELSE 0 END),3) share_score_1_2
FROM d JOIN r USING(order_id) GROUP BY 1 ORDER BY 1;

-- 1b: by days late
WITH d AS (
  SELECT order_id, date_diff('day', order_estimated_delivery_date, order_delivered_customer_date) dd
  FROM orders WHERE order_status='delivered' AND order_delivered_customer_date IS NOT NULL),
r AS (SELECT order_id, AVG(review_score) score FROM reviews GROUP BY 1)
SELECT CASE WHEN dd<=-7 THEN '1 more than 7d early' WHEN dd<0 THEN '2 1-6d early' WHEN dd=0 THEN '3 same day'
            WHEN dd<=7 THEN '4 1-7d late' WHEN dd<=14 THEN '5 8-14d late' ELSE '6 more than 14d late' END bucket,
  COUNT(*) orders, ROUND(AVG(r.score),2) avg_score, ROUND(AVG(CASE WHEN r.score<=2 THEN 1.0 ELSE 0 END),3) share_score_1_2
FROM d JOIN r USING(order_id) GROUP BY 1 ORDER BY 1;

-- 1c: late share by purchase month (2017-01 to 2018-08)
WITH d AS (
  SELECT order_purchase_timestamp p, order_delivered_customer_date dl, order_estimated_delivery_date es
  FROM orders WHERE order_status='delivered' AND order_delivered_customer_date IS NOT NULL)
SELECT strftime(p,'%Y-%m') ym, COUNT(*) orders, ROUND(AVG(CASE WHEN dl>es THEN 1.0 ELSE 0 END),3) late_share
FROM d WHERE p>='2017-01-01' AND p<'2018-09-01' GROUP BY 1 ORDER BY 1;
