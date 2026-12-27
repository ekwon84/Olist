-- Finding 3: customers do not come back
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

-- 3a. customers with more than one order
SELECT count(*) customers, sum((n>1)::int) repeaters, round(100*avg((n>1)::int),1) pct FROM (SELECT customer_unique_id,count(*) n FROM o GROUP BY 1);
CREATE TEMP VIEW f AS SELECT customer_unique_id,order_id,order_purchase_timestamp t,late,score,row_number() OVER w rn,lead(order_purchase_timestamp) OVER w nx FROM o LEFT JOIN r USING(order_id) WINDOW w AS (PARTITION BY customer_unique_id ORDER BY order_purchase_timestamp,order_id);
-- 3b. second order within 180 days, first orders Jan 2017-Feb 2018 (all have 180 days of follow-up), by review of first order
SELECT CASE WHEN score<=2 THEN 'low' WHEN score>=4 THEN 'high' ELSE 'mid/none' END first_review, count(*) n, round(100*avg(coalesce(nx<=t+INTERVAL 180 DAY,false)::int),1) pct_repeat FROM f WHERE rn=1 AND t>='2017-01-01' AND t<'2018-03-01' GROUP BY ROLLUP(1);
-- 3c. by category of first order
SELECT coalesce(product_category_name_english,'none') cat, count(*) n, round(100*avg(coalesce(nx<=t+INTERVAL 180 DAY,false)::int),1) pct_repeat FROM f JOIN (SELECT order_id,min(product_category_name) product_category_name FROM i JOIN products USING(product_id) GROUP BY 1) USING(order_id) LEFT JOIN categories USING(product_category_name) WHERE rn=1 AND t>='2017-01-01' AND t<'2018-03-01' GROUP BY 1 HAVING count(*)>1000 ORDER BY 3 DESC;
