-- One score per order (mean of its reviews). Late = delivered calendar date after promised calendar date.
CREATE OR REPLACE TEMP TABLE d AS
WITH r AS (SELECT order_id, avg(review_score) score, count(*) n, sum(review_score) tot, min(review_creation_date) created FROM reviews GROUP BY 1)
SELECT o.order_id, date_diff('day', order_estimated_delivery_date::DATE, order_delivered_customer_date::DATE) days_late,
       order_delivered_customer_date > order_estimated_delivery_date AS late_ts,
       customer_state, date_trunc('month',order_purchase_timestamp) mth, score, n, tot,
       created::DATE < order_delivered_customer_date::DATE AS review_before_delivery
FROM orders o JOIN customers USING(customer_id) LEFT JOIN r USING(order_id)
WHERE order_status='delivered' AND order_delivered_customer_date IS NOT NULL;

SELECT days_late>0 late, count(*) orders, count(score) reviewed_orders, round(avg(score),3) avg_score_per_order,
  round(sum(tot)/sum(n),3) avg_score_per_review,
  round(100.0*count(*) FILTER (score<=2)/count(score),1) pct_score_1_2,
  round(100.0*count(*) FILTER (review_before_delivery)/count(score),1) pct_review_sent_before_delivery
FROM d GROUP BY 1 ORDER BY 1;
-- Sensitivity: timestamp comparison (arrivals on the promised day count as late)
SELECT late_ts, count(score) reviewed_orders, round(avg(score),3) avg_score FROM d GROUP BY 1 ORDER BY 1;
-- Reviews sent on or after delivery only
SELECT days_late>0 late, count(score) n, round(avg(score),3) avg_score FROM d WHERE NOT review_before_delivery GROUP BY 1 ORDER BY 1;
-- By lateness
SELECT CASE WHEN days_late<=0 THEN '0 not late' WHEN days_late<=3 THEN '1: 1-3 days' WHEN days_late<=7 THEN '2: 4-7 days' WHEN days_late<=14 THEN '3: 8-14 days' ELSE '4: 15+ days' END band,
 count(score) n, round(avg(score),3) avg_score FROM d GROUP BY 1 ORDER BY 1;
-- Does the gap hold within states?
SELECT count(*) states, count(*) FILTER (gap<0) states_late_lower, round(min(gap),2) min_gap, round(max(gap),2) max_gap
FROM (SELECT customer_state, avg(score) FILTER (days_late>0)-avg(score) FILTER (days_late<=0) gap FROM d GROUP BY 1);
