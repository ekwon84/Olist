-- Finding 2: late delivery and review scores
-- Row = delivered order with a delivered date. Late = delivered after the estimated date.
-- Review score = average of review_score per order (an order can have more than one review).
WITH r AS (SELECT order_id, avg(review_score) AS score FROM reviews GROUP BY 1)
SELECT CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 'late' ELSE 'on time' END AS timing,
       count(*) AS delivered_orders,
       round(100.0*count(*)/sum(count(*)) OVER (),2) AS share_pct,
       round(avg(r.score),2) AS avg_review,
       round(100.0*avg(CASE WHEN r.score IS NULL THEN NULL WHEN r.score <= 2 THEN 1 ELSE 0 END),1) AS pct_1_2_stars_of_reviewed,
       count(r.score) AS reviewed_orders,
       round(avg(date_diff('day', o.order_estimated_delivery_date, o.order_delivered_customer_date)),1) AS avg_days_vs_estimate
FROM orders o
LEFT JOIN r USING (order_id)
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1 ORDER BY 1;

-- Late orders by month, 2017-01 to 2018-08
WITH r AS (SELECT order_id, avg(review_score) AS score FROM reviews GROUP BY 1)
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') AS m,
       count(*) AS delivered,
       round(100.0*avg(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END),1) AS late_pct,
       round(avg(r.score),2) AS avg_review
FROM orders o LEFT JOIN r USING (order_id)
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY 1 ORDER BY 1;
