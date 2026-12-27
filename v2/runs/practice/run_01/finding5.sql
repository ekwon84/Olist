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

-- FINDING 5: a small group of sellers generates a disproportionate share of low reviews
CREATE OR REPLACE TEMP VIEW so AS SELECT x.*, score, late, is_del, date_diff('second',order_purchase_timestamp,order_delivered_carrier_date)/86400.0 AS hand, order_purchase_timestamp t FROM (SELECT order_id,seller_id,sum(price) p FROM c_items GROUP BY 1,2) x JOIN c_orders USING(order_id) JOIN c_reviews USING(order_id);
CREATE OR REPLACE TEMP VIEW s AS SELECT seller_id, count(*) n, sum(p) p, avg((score<=2)::int) low_rate, count(*) FILTER(score<=2) low_n, avg(late::int) late_rate, avg(hand) hand, count(*) FILTER(score<=2 AND NOT late AND is_del) low_ontime FROM so GROUP BY 1;
-- 5a flagged = 100+ reviewed orders and 20%+ scoring 1-2
SELECT (n>=100 AND low_rate>=0.2) flagged, count(*) sellers, sum(n) orders, sum(n)/sum(sum(n)) OVER() order_share, sum(p) sales, sum(p)/sum(sum(p)) OVER() sales_share, sum(low_n) low, sum(low_n)/sum(sum(low_n)) OVER() low_share, sum(low_n)/sum(n) low_rate FROM s GROUP BY 1;
-- 5b dispatch time, lateness, on-time low rate
SELECT coalesce(n>=100 AND low_rate>=0.2,false) flagged, avg(so.hand) days_to_carrier, median(so.hand) median_days_to_carrier, avg(late::int) late_rate, avg((score<=2)::int) FILTER(NOT late AND is_del) low_rate_on_time FROM so JOIN s USING(seller_id) GROUP BY 1;
-- 5c biggest flagged sellers
SELECT s.*, (SELECT mode(product_category_name) FROM c_items i JOIN products USING(product_id) WHERE i.seller_id=s.seller_id) main_category FROM s WHERE n>=100 AND low_rate>=0.2 ORDER BY low_n DESC;
-- 5d persistence: sellers low-rated before Feb 2018, and after (50+ reviewed orders in each period)
WITH h AS (SELECT seller_id, avg((score<=2)::int) FILTER(t<'2018-02-01') b1, avg((score<=2)::int) FILTER(t>='2018-02-01') b2, count(*) FILTER(t<'2018-02-01') n1, count(*) FILTER(t>='2018-02-01') n2 FROM so GROUP BY 1)
SELECT b1>=0.2 low_before, count(*) sellers, avg(b2) low_rate_after FROM h WHERE n1>=50 AND n2>=50 GROUP BY 1;
