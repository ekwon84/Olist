-- Finding 2: sales have stopped growing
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

-- 2a. monthly sales, orders, active sellers; sales split by when the seller first sold
WITH f AS (SELECT seller_id,min(order_purchase_timestamp) ft FROM i JOIN o USING(order_id) GROUP BY 1)
SELECT strftime(order_purchase_timestamp,'%Y-%m') m, round(sum(price)) sales, count(distinct i.order_id) orders, count(distinct seller_id) sellers, round(sum(price)/count(distinct seller_id)) sales_per_seller,
 round(sum(price) FILTER (WHERE ft<'2018-01-01')) sales_2017_sellers, count(distinct seller_id) FILTER (WHERE ft<'2018-01-01') n_2017_sellers, round(sum(price) FILTER (WHERE ft>='2018-01-01')) sales_new
FROM i JOIN o USING(order_id) JOIN f USING(seller_id) WHERE order_purchase_timestamp>='2017-01-01' AND order_purchase_timestamp<'2018-09-01' GROUP BY 1 ORDER BY 1;
-- 2b. Jan-May vs Jun-Jul 2018 monthly averages (August is left out: orders stop on 29 August)
SELECT CASE WHEN order_purchase_timestamp<'2018-06-01' THEN 'Jan-May' ELSE 'Jun-Jul' END p, round(sum(price)/count(distinct month(order_purchase_timestamp))) sales_pm, round(count(distinct i.order_id)/count(distinct month(order_purchase_timestamp))) orders_pm, round(sum(price)/count(distinct i.order_id),1) avg_order FROM i JOIN o USING(order_id) WHERE order_purchase_timestamp>='2018-01-01' AND order_purchase_timestamp<'2018-08-01' GROUP BY 1;
