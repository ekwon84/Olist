-- Finding 1: late delivery drives bad reviews
-- Cleaned layer (temporary views; the database is not changed)
-- 1) exact duplicate item lines removed; 2) freight of SC sellers from 2018-06-01 divided by 100 (stored in centavos);
-- 3) RJ delivery dates with day<=12 have day and month swapped back; 4) review scores created 4-24 June 2018 un-inverted (6-score);
-- 5) seller b7c0... treated as the continuation of 4869... (same zip prefix, 19 shared products, starts the day after the other stops)
CREATE TEMP VIEW o AS
SELECT x.* EXCLUDE (dlv), dlv, date_diff('day',order_purchase_timestamp,dlv) AS days, dlv::date>order_estimated_delivery_date::date AS late,
 date_diff('day',order_estimated_delivery_date,dlv) AS days_late
FROM (SELECT o.*, customer_unique_id, customer_state,
 CASE WHEN customer_state='RJ' AND day(order_delivered_customer_date)<=12 THEN
  make_timestamp(year(order_delivered_customer_date),day(order_delivered_customer_date),month(order_delivered_customer_date),hour(order_delivered_customer_date),minute(order_delivered_customer_date),second(order_delivered_customer_date))
  ELSE order_delivered_customer_date END AS dlv
 FROM orders o JOIN customers USING(customer_id)) x;
CREATE TEMP VIEW i AS
SELECT d.* EXCLUDE (seller_id,freight_value), seller_state,
 CASE WHEN d.seller_id='b7c0d25e91fa4e6c8a3f5d1720e94b68' THEN '4869f7a5dfa277a7dca6462dcf3b52b2' ELSE d.seller_id END AS seller_id,
 CASE WHEN seller_state='SC' AND order_purchase_timestamp>='2018-06-01' THEN freight_value/100 ELSE freight_value END AS freight
FROM (SELECT DISTINCT * FROM items) d JOIN sellers s ON s.seller_id=d.seller_id JOIN orders USING(order_id);
CREATE TEMP VIEW r AS -- one average score per order
SELECT order_id, avg(CASE WHEN review_creation_date BETWEEN '2018-06-04' AND '2018-06-24' THEN 6-review_score ELSE review_score END) AS score
FROM reviews GROUP BY 1;

CREATE TEMP VIEW d AS SELECT * FROM o WHERE order_status='delivered' AND dlv IS NOT NULL;
-- 1a. low scores (average review 1-2) late vs on time, and share of all low scores
SELECT late, count(*) reviewed_orders, round(avg(score),2) score, round(100*avg((score<=2)::int),1) pct_low, round(100*sum((score<=2)::int)/sum(sum((score<=2)::int)) OVER (),1) share_of_low FROM d JOIN r USING(order_id) GROUP BY 1;
-- 1b. seller handover vs transit
WITH l AS (SELECT order_id,max(shipping_limit_date) lim FROM i GROUP BY 1)
SELECT late, count(*) orders, round(100*avg((order_delivered_carrier_date>lim)::int),1) pct_seller_missed_deadline, round(avg(date_diff('hour',order_purchase_timestamp,order_delivered_carrier_date))/24,1) days_to_carrier, round(avg(date_diff('hour',order_delivered_carrier_date,dlv))/24,1) days_in_transit FROM d JOIN l USING(order_id) GROUP BY 1;
-- 1c. overall and peak months
SELECT strftime(order_purchase_timestamp,'%Y-%m') IN ('2017-11','2018-02','2018-03') AS peak, count(*) orders, sum(late::int) late_orders, round(100*avg(late::int),1) pct_late, round(100*sum(late::int)/sum(sum(late::int)) OVER (),1) share_of_late FROM d GROUP BY 1;
-- 1d. RJ vs SP
SELECT customer_state, count(*) orders, round(100*avg(late::int),1) pct_late, round(100*sum(late::int)/(SELECT sum(late::int) FROM d),1) share_of_late, round(100*count(*)/(SELECT count(*) FROM d),1) share_of_orders FROM d GROUP BY 1 ORDER BY 2 DESC LIMIT 6;
SELECT customer_state, strftime(order_purchase_timestamp,'%Y-%m') m, round(100*avg(late::int),1) pct_late FROM d WHERE customer_state IN ('RJ','SP') AND order_purchase_timestamp>='2017-11-01' GROUP BY 1,2 ORDER BY 1,2;
