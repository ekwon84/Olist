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

-- FINDING 4: growth has stalled while sellers keep joining
SELECT strftime(order_purchase_timestamp,'%Y-%m') AS month, count(DISTINCT order_id) orders, sum(price) sales, count(DISTINCT seller_id) active_sellers, count(DISTINCT order_id)/count(DISTINCT seller_id) orders_per_seller, sum(price)/count(DISTINCT seller_id) sales_per_seller FROM c_items JOIN c_orders USING(order_id) WHERE order_purchase_timestamp>='2017-01-01' AND order_purchase_timestamp<'2018-09-01' GROUP BY 1 ORDER BY 1;
SELECT CASE WHEN order_purchase_timestamp<'2018-05-01' THEN 'Jan-Apr 18' ELSE 'May-Aug 18' END AS period, count(DISTINCT order_id) orders, sum(price) sales, count(DISTINCT seller_id) sellers FROM c_items JOIN c_orders USING(order_id) WHERE order_purchase_timestamp>='2018-01-01' AND order_purchase_timestamp<'2018-09-01' GROUP BY 1;
-- first-time buyers as share of 2018 orders
SELECT avg((order_purchase_timestamp=t)::int) first_time_share FROM c_orders JOIN (SELECT customer_unique_id,min(order_purchase_timestamp) t FROM c_orders GROUP BY 1) USING(customer_unique_id) WHERE order_purchase_timestamp>='2018-01-01' AND order_purchase_timestamp<'2018-09-01';
-- categories Jan-Apr v May-Aug
SELECT product_category_name, sum(price) FILTER(order_purchase_timestamp<'2018-05-01') jan_apr, sum(price) FILTER(order_purchase_timestamp>='2018-05-01') may_aug, may_aug-jan_apr AS diff, may_aug/jan_apr-1 AS chg FROM c_items JOIN c_orders USING(order_id) JOIN products USING(product_id) WHERE order_purchase_timestamp>='2018-01-01' AND order_purchase_timestamp<'2018-09-01' GROUP BY 1 HAVING sum(price)>150000 ORDER BY diff;
SELECT customer_state, count(*) FILTER(order_purchase_timestamp<'2018-05-01') jan_apr, count(*) FILTER(order_purchase_timestamp>='2018-05-01') may_aug, may_aug/jan_apr-1 AS chg FROM c_orders WHERE order_purchase_timestamp>='2018-01-01' AND order_purchase_timestamp<'2018-09-01' GROUP BY 1 ORDER BY 2 DESC LIMIT 6;
