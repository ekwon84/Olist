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

-- FINDING 3: customers rarely return
-- 3a customers and share with more than one order (cancelled/unavailable orders excluded)
SELECT count(*) customers, count(*) FILTER(n>1) repeaters, avg((n>1)::int) repeat_rate FROM (SELECT customer_unique_id,count(*) n FROM c_orders WHERE order_status NOT IN('canceled','unavailable') GROUP BY 1);
-- 3b return on a later day within 180 days, first purchase before Mar 2018, by first-order experience
CREATE OR REPLACE TEMP VIEW f AS SELECT customer_unique_id, arg_min(order_id,order_purchase_timestamp) order_id, min(order_purchase_timestamp) t FROM c_orders GROUP BY 1;
CREATE OR REPLACE TEMP VIEW r AS SELECT f.*, EXISTS(SELECT 1 FROM c_orders o WHERE o.customer_unique_id=f.customer_unique_id AND o.order_purchase_timestamp::date>f.t::date AND o.order_purchase_timestamp<=f.t+INTERVAL 180 DAY) back FROM f WHERE t<'2018-03-01';
SELECT CASE WHEN score>=5 THEN '5' WHEN score<=2 THEN '1-2' ELSE '3-4' END first_score, count(*) customers, avg(back::int) return_rate FROM r JOIN c_reviews USING(order_id) GROUP BY ROLLUP(1) ORDER BY 1;
-- 3c by first purchase quarter
SELECT date_trunc('quarter',t)::date q, count(*) customers, avg(back::int) return_rate FROM r GROUP BY 1 ORDER BY 1;
-- 3d by first category
SELECT product_category_name, count(*) customers, avg(back::int) return_rate FROM r JOIN (SELECT order_id,min(product_id) product_id FROM c_items GROUP BY 1) USING(order_id) JOIN products USING(product_id) GROUP BY 1 HAVING count(*)>1000 ORDER BY 3 DESC;
