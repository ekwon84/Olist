-- Corrected views (temporary; the source data is untouched)
-- items: repeated May 2018 rows removed; SC-seller freight from Jun 2018 divided by 100 (stored in centavos)
CREATE OR REPLACE TEMP VIEW c_items AS
SELECT i.* EXCLUDE(freight_value),
  CASE WHEN s.seller_state='SC' AND o.order_purchase_timestamp>='2018-06-01' THEN i.freight_value/100 ELSE i.freight_value END AS freight_value,
  s.seller_state
FROM (SELECT DISTINCT * FROM items) i JOIN orders o USING(order_id) JOIN sellers s USING(seller_id);
-- orders: Rio de Janeiro delivery dates with day and month swapped are swapped back
CREATE OR REPLACE TEMP VIEW c_orders AS
SELECT *, order_status='delivered' AND delivered_at IS NOT NULL AS is_del,
  delivered_at::date > order_estimated_delivery_date::date AS late,
  date_diff('second',order_purchase_timestamp,delivered_at)/86400.0 AS total_days
FROM (SELECT o.*, c.customer_unique_id, c.customer_state,
  CASE WHEN c.customer_state='RJ' AND day(o.order_delivered_customer_date)<=12
   THEN make_timestamp(year(o.order_delivered_customer_date),day(o.order_delivered_customer_date),month(o.order_delivered_customer_date),hour(o.order_delivered_customer_date),minute(o.order_delivered_customer_date),second(o.order_delivered_customer_date))
   ELSE o.order_delivered_customer_date END AS delivered_at
 FROM orders o JOIN customers c USING(customer_id));
-- reviews: scores created 4-24 Jun 2018 are stored reversed (5 as 1); one average score per order
CREATE OR REPLACE TEMP VIEW c_reviews AS
SELECT order_id, avg(CASE WHEN review_creation_date>='2018-06-04' AND review_creation_date<'2018-06-25' THEN 6-review_score ELSE review_score END) AS score
FROM reviews GROUP BY 1;

-- FINDING 1: late delivery
-- 1a overall late rate, reviews
SELECT count(*) delivered, sum(late::int) late_orders, avg(late::int) late_rate, median(total_days) median_days, avg(date_diff('day',order_purchase_timestamp,order_estimated_delivery_date)) promised_days FROM c_orders WHERE is_del;
SELECT late, count(*) reviewed_orders, avg(score) avg_score, avg((score<=2)::int) low_rate, count(*) FILTER(score<=2) low_n, count(*) FILTER(score<=2)/sum(count(*) FILTER(score<=2)) OVER() share_of_low FROM c_orders JOIN c_reviews USING(order_id) WHERE is_del GROUP BY 1;
-- 1b where the time goes
SELECT late, avg(date_diff('second',order_purchase_timestamp,order_delivered_carrier_date))/86400 AS days_to_carrier, avg(date_diff('second',order_delivered_carrier_date,delivered_at))/86400 AS days_in_transit FROM c_orders WHERE is_del GROUP BY 1;
-- 1c did the seller miss its shipping deadline?
SELECT order_delivered_carrier_date>ship seller_missed_deadline, count(*) FILTER(late) late_orders, count(*) FILTER(late)/sum(count(*) FILTER(late)) OVER() share_of_late
FROM c_orders JOIN (SELECT order_id,max(shipping_limit_date) ship FROM c_items GROUP BY 1) USING(order_id) WHERE is_del GROUP BY 1;
-- 1d by month and state
SELECT strftime(order_purchase_timestamp,'%Y-%m') AS month, count(*) n, avg(late::int) late_rate FROM c_orders WHERE is_del GROUP BY 1 ORDER BY 1;
SELECT customer_state, count(*) n, avg(late::int) late_rate, avg(late::int) FILTER(order_purchase_timestamp>='2017-11-01' AND order_purchase_timestamp<'2018-04-01') late_nov_mar, avg(late::int) FILTER(NOT(order_purchase_timestamp>='2017-11-01' AND order_purchase_timestamp<'2018-04-01')) late_other FROM c_orders WHERE is_del GROUP BY 1 ORDER BY 2 DESC LIMIT 8;
