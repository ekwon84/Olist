-- ===== clean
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

-- ===== explore1
SELECT table_name,column_name,data_type FROM information_schema.columns ORDER BY 1,ordinal_position;
SELECT 'customers' t,count(*) n,count(distinct customer_id) k FROM customers UNION ALL SELECT 'orders',count(*),count(distinct order_id) FROM orders UNION ALL SELECT 'items',count(*),count(distinct order_id) FROM items UNION ALL SELECT 'payments',count(*),count(distinct order_id) FROM payments UNION ALL SELECT 'reviews',count(*),count(distinct review_id) FROM reviews UNION ALL SELECT 'reviews_orders',count(*),count(distinct order_id) FROM reviews UNION ALL SELECT 'products',count(*),count(distinct product_id) FROM products UNION ALL SELECT 'sellers',count(*),count(distinct seller_id) FROM sellers UNION ALL SELECT 'geo',count(*),count(distinct geolocation_zip_code_prefix) FROM geolocation UNION ALL SELECT 'cat',count(*),count(distinct product_category_name) FROM categories;
SELECT order_status,count(*),count(order_delivered_customer_date) FROM orders GROUP BY 1 ORDER BY 2 DESC;
SELECT strftime(order_purchase_timestamp::timestamp,'%Y-%m') m,count(*) n,avg((order_status='delivered')::int) del,
 avg(date_diff('second',order_purchase_timestamp::timestamp,order_delivered_customer_date::timestamp)/86400.0) AS avg_days,
 avg((order_delivered_customer_date::timestamp::date>order_estimated_delivery_date::timestamp::date)::int) late FROM orders GROUP BY 1 ORDER BY 1;
SELECT * FROM orders LIMIT 2; SELECT * FROM items LIMIT 2; SELECT * FROM payments LIMIT 2; SELECT * FROM products LIMIT 2; SELECT * FROM geolocation LIMIT 2;
SELECT min(price),max(price),median(price),sum(price),sum(freight_value) FROM items;
SELECT payment_type,count(*),sum(payment_value),avg(payment_installments),avg(payment_value) FROM payments GROUP BY 1;
SELECT review_score,count(*) FROM reviews GROUP BY 1 ORDER BY 1;
SELECT n,count(*) FROM (SELECT customer_unique_id,count(*) n FROM orders JOIN customers USING(customer_id) GROUP BY 1) GROUP BY 1 ORDER BY 1;
-- ===== explore2
SELECT count(*) n, count(distinct (order_id,order_item_id)) k, (SELECT count(*) FROM (SELECT DISTINCT * FROM items)) d FROM items;
SELECT strftime(order_purchase_timestamp,'%Y-%m') m,count(*) n,count(distinct (order_id,order_item_id)) k,sum(price) p,sum(freight_value) f,median(freight_value) mf,median(price) mp,max(freight_value) mx, avg((freight_value>price)::int) fgtp FROM items JOIN orders USING(order_id) GROUP BY 1 ORDER BY 1;
WITH d AS (SELECT order_id,order_item_id FROM items GROUP BY 1,2 HAVING count(*)>1) SELECT i.* FROM items i JOIN d USING(order_id,order_item_id) ORDER BY 1,2 LIMIT 10;
SELECT s.seller_state,count(*) n,count(distinct (order_id,order_item_id)) k,median(freight_value) mf,avg(freight_value) af FROM items JOIN sellers s USING(seller_id) GROUP BY 1 ORDER BY 2 DESC LIMIT 12;
SELECT strftime(order_purchase_timestamp,'%Y-%m') m,
 count(*) FILTER (order_approved_at<order_purchase_timestamp) a, count(*) FILTER(order_delivered_carrier_date<order_approved_at) b,count(*) FILTER(order_delivered_carrier_date<order_purchase_timestamp) b2, count(*) FILTER(order_delivered_customer_date<order_delivered_carrier_date) c, count(*) FILTER(order_delivered_customer_date<order_purchase_timestamp) d,
 median(date_diff('hour',order_purchase_timestamp,order_approved_at)) ap, avg(date_diff('hour',order_approved_at,order_delivered_carrier_date))/24 hand, avg(date_diff('hour',order_delivered_carrier_date,order_delivered_customer_date))/24 tran, median(date_diff('hour',order_purchase_timestamp,order_delivered_customer_date))/24 med, avg(date_diff('day',order_purchase_timestamp,order_estimated_delivery_date)) est FROM orders GROUP BY 1 ORDER BY 1;
WITH i AS (SELECT order_id,sum(price+freight_value) t FROM items GROUP BY 1), i2 AS (SELECT order_id,sum(price+freight_value) t FROM (SELECT DISTINCT * FROM items) GROUP BY 1), p AS (SELECT order_id,sum(payment_value) v FROM payments GROUP BY 1)
SELECT strftime(order_purchase_timestamp,'%Y-%m') m,count(*),avg((abs(i.t-v)<0.05)::int) raw_ok,avg((abs(i2.t-v)<0.05)::int) dedup_ok,sum(i2.t),sum(v) FROM orders JOIN i USING(order_id) JOIN i2 USING(order_id) JOIN p USING(order_id) GROUP BY 1 ORDER BY 1;
SELECT customer_state,count(*) FROM customers GROUP BY 1 ORDER BY 2 DESC;
SELECT count(*) FROM items i LEFT JOIN products p USING(product_id) WHERE p.product_id IS NULL;
SELECT count(*) FROM items i LEFT JOIN sellers p USING(seller_id) WHERE p.seller_id IS NULL;
SELECT count(*) FROM payments; SELECT count(*) FROM (SELECT DISTINCT * FROM payments);
SELECT count(*) FROM reviews; SELECT count(*) FROM (SELECT DISTINCT * FROM reviews);
SELECT strftime(order_purchase_timestamp,'%Y-%m') m,avg(review_score),count(*),sum((review_score=1)::int) FROM reviews JOIN orders USING(order_id) GROUP BY 1 ORDER BY 1;
-- ===== explore3
SELECT count(*),count(product_category_name),count(distinct product_category_name) FROM products;
SELECT DISTINCT product_category_name FROM products ANTI JOIN categories USING(product_category_name);
SELECT customer_state, avg(date_diff('hour',order_purchase_timestamp,order_delivered_customer_date))/24 d, min(date_diff('hour',order_purchase_timestamp,order_delivered_customer_date))/24 mn, count(*) n, count(*) FILTER(order_delivered_customer_date<order_purchase_timestamp) neg, count(*) FILTER(order_delivered_customer_date<order_delivered_carrier_date) neg2 FROM orders JOIN customers USING(customer_id) GROUP BY 1 ORDER BY 4 DESC;
SELECT date_trunc('week',order_purchase_timestamp)::date w,count(*),avg(date_diff('hour',order_purchase_timestamp,order_delivered_customer_date))/24 d FROM orders GROUP BY 1 ORDER BY 1;
SELECT payment_type,strftime(order_purchase_timestamp,'%Y-%m') m,count(*),avg(payment_value),avg(payment_installments) FROM payments JOIN orders USING(order_id) GROUP BY 1,2 ORDER BY 1,2;
SELECT min(product_weight_g),median(product_weight_g),max(product_weight_g),count(*) FILTER(product_weight_g=0) FROM products;
-- ===== explore4
-- RJ dates
SELECT order_purchase_timestamp p,order_delivered_carrier_date c,order_delivered_customer_date d,order_estimated_delivery_date e FROM orders JOIN customers USING(customer_id) WHERE customer_state='RJ' AND order_delivered_customer_date<order_purchase_timestamp LIMIT 12;
-- day/month distribution of delivered date, RJ vs SP
SELECT day(order_delivered_customer_date) dd,count(*) FILTER(customer_state='RJ') rj,count(*) FILTER(customer_state='SP') sp FROM orders JOIN customers USING(customer_id) GROUP BY 1 ORDER BY 1;
SELECT strftime(order_delivered_customer_date,'%Y-%m') m,count(*) FILTER(customer_state='RJ') rj,count(*) FILTER(customer_state='SP') sp FROM orders JOIN customers USING(customer_id) GROUP BY 1 ORDER BY 1;
-- reviews by week of creation and purchase
SELECT date_trunc('week',review_creation_date)::date w,count(*),avg(review_score),avg((review_score=1)::int),avg((review_score=5)::int) FROM reviews WHERE review_creation_date>='2018-04-01' GROUP BY 1 ORDER BY 1;
SELECT review_creation_date::date w,count(*),avg(review_score) FROM reviews WHERE review_creation_date BETWEEN '2018-05-20' AND '2018-07-15' GROUP BY 1 ORDER BY 1;
SELECT review_score,review_comment_message FROM reviews WHERE review_creation_date BETWEEN '2018-06-05' AND '2018-06-20' AND review_comment_message IS NOT NULL AND review_score IN (1,5) LIMIT 16;
-- SC freight
SELECT strftime(order_purchase_timestamp,'%Y-%m') m,s.seller_state='SC' sc,count(*),median(freight_value),min(freight_value),max(freight_value),count(*) FILTER(freight_value>400) FROM items JOIN orders USING(order_id) JOIN sellers s USING(seller_id) WHERE order_purchase_timestamp>='2018-04-01' GROUP BY 1,2 ORDER BY 2,1;
SELECT order_purchase_timestamp::date d,median(freight_value),median(shipping_limit_date) FROM items JOIN orders USING(order_id) JOIN sellers s USING(seller_id) WHERE seller_state='SC' AND order_purchase_timestamp BETWEEN '2018-05-26' AND '2018-06-06' GROUP BY 1 ORDER BY 1;
-- test scale: payment minus price vs freight, single item, SC from Jun 2018
SELECT count(*), avg((abs(i.price+i.freight_value/100-p.v)<0.05)::int) ok100, avg((abs(i.price+i.freight_value-p.v)<0.05)::int) okraw FROM (SELECT order_id,sum(price) price,sum(freight_value) freight_value,min(seller_id) seller_id,count(distinct seller_id) ns FROM items GROUP BY 1) i JOIN orders USING(order_id) JOIN sellers s USING(seller_id) JOIN (SELECT order_id,sum(payment_value) v FROM payments GROUP BY 1) p USING(order_id) WHERE ns=1 AND seller_state='SC' AND order_purchase_timestamp>='2018-06-01';
-- other possible corruption: seller state / category / weight / customers
SELECT strftime(order_purchase_timestamp,'%Y-%m') m,count(*) n,avg((customer_state='SP')::int) sp,avg((customer_state='RJ')::int) rj,avg((order_status='canceled')::int) canc,avg((order_status='unavailable')::int) una,count(distinct customer_unique_id) u FROM orders JOIN customers USING(customer_id) GROUP BY 1 ORDER BY 1;
SELECT product_category_name,count(*) n,sum(price),avg(price),median(price),median(product_weight_g) FROM (SELECT DISTINCT * FROM items) JOIN products USING(product_id) GROUP BY 1 ORDER BY 3 DESC LIMIT 25;
SELECT product_category_name,strftime(order_purchase_timestamp,'%Y-%m') m,count(*),sum(price) FROM (SELECT DISTINCT * FROM items) JOIN products USING(product_id) JOIN orders USING(order_id) WHERE order_purchase_timestamp>='2018-01-01' AND product_category_name IN ('beleza_saude','relogios_presentes','cama_mesa_banho','esporte_lazer','informatica_acessorios') OR product_category_name IS NULL GROUP BY 1,2 ORDER BY 1,2;
SELECT extract(hour from order_purchase_timestamp) h,count(*) FROM orders GROUP BY 1 ORDER BY 1;
SELECT date_trunc('week',order_purchase_timestamp)::date w,count(*) FILTER(order_delivered_customer_date>order_estimated_delivery_date) late,avg(date_diff('day',order_purchase_timestamp,order_estimated_delivery_date)) FROM orders WHERE order_purchase_timestamp>'2018-04-20' GROUP BY 1 ORDER BY 1;
-- ===== explore5
WITH r AS (SELECT o.*,customer_state,order_delivered_customer_date d FROM orders o JOIN customers USING(customer_id) WHERE order_delivered_customer_date IS NOT NULL),
f AS (SELECT *,CASE WHEN day(d)<=12 THEN make_timestamp(year(d),day(d),month(d),hour(d),minute(d),second(d)) ELSE d END s FROM r)
SELECT customer_state='RJ' rj,day(d)<=12 dle12,count(*),count(*) FILTER(d<order_purchase_timestamp) raw_neg,count(*) FILTER(s<order_purchase_timestamp) swap_neg,count(*) FILTER(d<order_delivered_carrier_date) raw_negc,count(*) FILTER(s<order_delivered_carrier_date) swap_negc,max(d),max(s),avg(date_diff('hour',order_purchase_timestamp,d))/24,avg(date_diff('hour',order_purchase_timestamp,s))/24 FROM f GROUP BY 1,2;
WITH r AS (SELECT r.*, regexp_matches(lower(coalesce(review_comment_message,'')),'recomendo|excelente|ótim|otim|adorei|perfeito|muito bo[am]') AND NOT regexp_matches(lower(coalesce(review_comment_message,'')),'não|nao') pos FROM reviews r)
SELECT review_creation_date::date c,count(*),count(*) FILTER(pos) p,avg(review_score) FILTER(pos) sp,min(review_score) FILTER(pos), max(review_score) FILTER(pos) FROM r WHERE review_creation_date BETWEEN '2018-05-25' AND '2018-06-30' GROUP BY 1 ORDER BY 1;
WITH r AS (SELECT r.*, regexp_matches(lower(coalesce(review_comment_message,'')),'recomendo|excelente|ótim|otim|adorei|perfeito|muito bo[am]') AND NOT regexp_matches(lower(coalesce(review_comment_message,'')),'não|nao') pos FROM reviews r)
SELECT review_creation_date<'2018-06-01' pre, review_answer_timestamp::date a,count(*),count(*) FILTER(pos) p,avg(review_score) FILTER(pos) sp FROM r WHERE review_creation_date BETWEEN '2018-05-29' AND '2018-06-02' GROUP BY 1,2 ORDER BY 1,2;
SELECT review_creation_date::date c, order_delivered_customer_date<=order_estimated_delivery_date ontime,count(*),avg(review_score) FROM reviews JOIN orders USING(order_id) WHERE review_creation_date BETWEEN '2018-05-29' AND '2018-06-05' GROUP BY 1,2 ORDER BY 1,2;
-- sentiment by month, all months
WITH r AS (SELECT r.*, regexp_matches(lower(coalesce(review_comment_message,'')),'recomendo|excelente|ótim|otim|adorei|perfeito|muito bo[am]') AND NOT regexp_matches(lower(coalesce(review_comment_message,'')),'não|nao') pos FROM reviews r)
SELECT strftime(review_creation_date,'%Y-%m') c,count(*) FILTER(pos) p,avg(review_score) FILTER(pos) sp FROM r GROUP BY 1 ORDER BY 1;
-- ===== explore6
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

SELECT strftime(order_purchase_timestamp,'%Y-%m') m,count(*) n,avg(late::int) late,avg(total_days) d,avg(date_diff('hour',order_purchase_timestamp,order_delivered_carrier_date))/24 hand,avg(date_diff('hour',order_delivered_carrier_date,delivered_at))/24 tran,avg(score) s, avg(date_diff('day',order_purchase_timestamp,order_estimated_delivery_date)) prom FROM c_orders LEFT JOIN c_reviews USING(order_id) WHERE is_del GROUP BY 1 ORDER BY 1;
SELECT late,count(*),avg(score),avg((score<=2)::int),count(*) FILTER(score<=2) FROM c_orders JOIN c_reviews USING(order_id) WHERE is_del GROUP BY 1;
SELECT CASE WHEN NOT late THEN 0 ELSE least(date_diff('day',order_estimated_delivery_date,delivered_at),15) END dl,count(*),avg(score) FROM c_orders JOIN c_reviews USING(order_id) WHERE is_del GROUP BY 1 ORDER BY 1;
SELECT count(*),avg(late::int),avg(date_diff('day',order_purchase_timestamp,order_estimated_delivery_date)),median(total_days) FROM c_orders WHERE is_del;
SELECT customer_state,count(*) n,avg(late::int) late,avg(total_days) d,avg(date_diff('day',order_purchase_timestamp,order_estimated_delivery_date)) prom,avg(score) s,avg(date_diff('hour',order_delivered_carrier_date,delivered_at))/24 tran FROM c_orders LEFT JOIN c_reviews USING(order_id) WHERE is_del GROUP BY 1 ORDER BY 2 DESC;
-- late: missed ship limit?
WITH x AS (SELECT o.*,score,ship FROM c_orders o JOIN (SELECT order_id,max(shipping_limit_date) ship FROM c_items GROUP BY 1) USING(order_id) LEFT JOIN c_reviews USING(order_id) WHERE is_del)
SELECT order_delivered_carrier_date>ship sl,count(*),avg(late::int),sum(late::int),avg(score) FROM x GROUP BY 1;
SELECT late,avg(date_diff('hour',order_purchase_timestamp,order_delivered_carrier_date))/24,avg(date_diff('hour',order_delivered_carrier_date,delivered_at))/24 FROM c_orders WHERE is_del GROUP BY 1;
-- basket
WITH b AS (SELECT order_id,count(*) n,count(distinct seller_id) ns,count(distinct product_id) np,sum(price) p FROM c_items GROUP BY 1)
SELECT ns,least(n,4) n,count(*),avg(score),avg((score<=2)::int),avg(late::int),avg(is_del::int),sum(p) FROM b JOIN c_orders USING(order_id) LEFT JOIN c_reviews USING(order_id) GROUP BY 1,2 ORDER BY 1,2;
-- repeat
SELECT avg((n>1)::int),count(*),count(*) FILTER(n>1),avg(n) FROM (SELECT customer_unique_id,count(*) n FROM c_orders WHERE order_status not in('canceled','unavailable') GROUP BY 1);
WITH f AS (SELECT customer_unique_id,arg_min(order_id,order_purchase_timestamp) order_id,min(order_purchase_timestamp) t FROM c_orders GROUP BY 1),
r AS (SELECT f.*,EXISTS(SELECT 1 FROM c_orders o WHERE o.customer_unique_id=f.customer_unique_id AND o.order_purchase_timestamp>f.t AND o.order_purchase_timestamp<=f.t+interval 180 day) rep, EXISTS(SELECT 1 FROM c_orders o WHERE o.customer_unique_id=f.customer_unique_id AND o.order_purchase_timestamp::date>f.t::date AND o.order_purchase_timestamp<=f.t+interval 180 day) rep2 FROM f WHERE t<'2018-03-01')
SELECT round(score) s,late,count(*),avg(rep::int),avg(rep2::int) FROM r JOIN c_orders USING(order_id) LEFT JOIN c_reviews USING(order_id) WHERE is_del GROUP BY ROLLUP(1),2 ORDER BY 1,2;
-- sellers
WITH s AS (SELECT seller_id,min(seller_state) st,sum(price) p,count(distinct order_id) n FROM c_items GROUP BY 1), r AS (SELECT *,row_number() OVER(ORDER BY p DESC) rk,count(*) over() t FROM s)
SELECT CASE WHEN rk<=31 THEN '1%' WHEN rk<=0.1*t THEN '10%' WHEN rk<=0.2*t THEN '20%' ELSE 'rest' END g,count(*),sum(p),sum(p)/sum(sum(p)) over(),sum(n) FROM r GROUP BY 1;
SELECT seller_state,count(distinct seller_id),count(distinct order_id),sum(price),sum(price)/sum(sum(price)) over() FROM c_items GROUP BY 1 ORDER BY 4 DESC LIMIT 6;
-- growth
SELECT strftime(order_purchase_timestamp,'%Y-%m') m,count(distinct order_id),sum(price),sum(price)/count(distinct order_id) aov,count(distinct seller_id),sum(freight_value)/sum(price) FROM c_items JOIN c_orders USING(order_id) GROUP BY 1 ORDER BY 1;
-- ===== explore7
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

-- worst sellers
WITH s AS (SELECT seller_id,min(seller_state) st,count(*) n,sum(p) p,avg(score) s,avg((score<=2)::int) bad,sum((score<=2)::int) nb,avg(late::int) late,avg(date_diff('hour',order_purchase_timestamp,order_delivered_carrier_date))/24 hand FROM (SELECT order_id,seller_id,min(seller_state) seller_state,sum(price) p FROM c_items GROUP BY 1,2) JOIN c_orders USING(order_id) JOIN c_reviews USING(order_id) GROUP BY 1)
SELECT * FROM s WHERE n>=100 ORDER BY bad DESC LIMIT 25;
WITH s AS (SELECT seller_id,count(*) n,sum(p) p,avg((score<=2)::int) bad,sum((score<=2)::int) nb,sum(((score<=2) and not coalesce(late,true))::int) nbo FROM (SELECT order_id,seller_id,min(seller_state) seller_state,sum(price) p FROM c_items GROUP BY 1,2) JOIN c_orders USING(order_id) JOIN c_reviews USING(order_id) GROUP BY 1)
SELECT n>=100 big,bad>=0.2 b,count(*),sum(n),sum(p),sum(nb),sum(nb)/sum(n) r,sum(nbo) FROM s GROUP BY 1,2;
-- persistence H1 v H2
WITH x AS (SELECT DISTINCT order_id,seller_id FROM c_items), s AS (SELECT seller_id,avg((score<=2)::int) FILTER(order_purchase_timestamp<'2018-02-01') b1,avg((score<=2)::int) FILTER(order_purchase_timestamp>='2018-02-01') b2,count(*) FILTER(order_purchase_timestamp<'2018-02-01') n1,count(*) FILTER(order_purchase_timestamp>='2018-02-01') n2 FROM x JOIN c_orders USING(order_id) JOIN c_reviews USING(order_id) GROUP BY 1)
SELECT corr(b1,b2),count(*),avg(b2) FILTER(b1>=.2) ,avg(b2) FILTER(b1<.2) FROM s WHERE n1>=50 AND n2>=50;
-- categories
WITH x AS (SELECT order_id,product_category_name c,sum(price) p,sum(freight_value) f FROM c_items JOIN products USING(product_id) GROUP BY 1,2)
SELECT c,count(*) n,sum(p) p,sum(f)/sum(p) fr,avg(score),avg((score<=2)::int) bad,avg((score<=2)::int) FILTER(is_del AND NOT late) bad_ontime,avg(late::int) late FROM x JOIN c_orders USING(order_id) LEFT JOIN c_reviews USING(order_id) GROUP BY 1 HAVING count(*)>400 ORDER BY 3 DESC;
-- freight burden
SELECT CASE WHEN price<30 THEN 'a<30' WHEN price<50 THEN 'b30-50' WHEN price<100 THEN 'c50-100' WHEN price<200 THEN 'd100-200' ELSE 'e200+' END b,count(*),avg(freight_value),sum(freight_value)/sum(price),sum(price) FROM c_items GROUP BY 1 ORDER BY 1;
SELECT customer_state=seller_state same,count(*),avg(freight_value),sum(freight_value)/sum(price),avg(total_days),avg(late::int),avg(price) FROM c_items JOIN c_orders USING(order_id) GROUP BY 1;
SELECT CASE WHEN customer_state IN ('SP') THEN 'SP' WHEN customer_state='RJ' THEN 'RJ' WHEN customer_state IN ('MG','ES') THEN 'MG/ES' WHEN customer_state IN('PR','SC','RS') THEN 'S' WHEN customer_state IN ('BA','PE','CE','MA','PB','PI','RN','AL','SE') THEN 'NE' WHEN customer_state IN('DF','GO','MT','MS') THEN 'CW' ELSE 'N' END r,count(distinct order_id),sum(price),avg(freight_value),sum(freight_value)/sum(price),avg(total_days),avg(late::int),avg((seller_state=customer_state)::int),avg(price) FROM c_items JOIN c_orders USING(order_id) GROUP BY 1 ORDER BY 2 DESC;
-- payments
SELECT least(mi,10) i,count(*),avg(v),sum(v) FROM (SELECT order_id,max(payment_installments) mi,sum(payment_value) v FROM payments WHERE payment_type='credit_card' GROUP BY 1) GROUP BY 1 ORDER BY 1;
SELECT payment_type,sum(payment_value)/sum(sum(payment_value)) over() FROM payments GROUP BY 1;
-- totals raw vs corrected
SELECT count(distinct order_id),sum(price),sum(freight_value) FROM c_items;
SELECT order_status,count(*),sum(p),avg(score) FROM c_orders LEFT JOIN (SELECT order_id,sum(price) p FROM c_items GROUP BY 1) USING(order_id) LEFT JOIN c_reviews USING(order_id) GROUP BY 1 ORDER BY 2 DESC;
-- multi-seller: when non-single items, comments
WITH b AS (SELECT order_id,count(distinct seller_id) ns,count(*) n FROM c_items GROUP BY 1) SELECT ns>1 ms,late,count(*),avg(score),avg((score<=2)::int) FROM b JOIN c_orders USING(order_id) JOIN c_reviews USING(order_id) WHERE is_del GROUP BY 1,2 ORDER BY 1,2;
WITH b AS (SELECT order_id FROM c_items GROUP BY 1 HAVING count(distinct seller_id)>1) SELECT review_score,left(review_comment_message,200) FROM reviews JOIN b USING(order_id) JOIN c_orders o USING(order_id) WHERE is_del AND NOT late AND review_score<=2 AND review_comment_message IS NOT NULL LIMIT 12;
-- drivers in Nov/Feb-Mar late: route
SELECT strftime(order_purchase_timestamp,'%Y-%m') m,customer_state,count(*),avg(late::int) FROM c_orders WHERE is_del AND customer_state IN('SP','RJ','MG','BA') AND strftime(order_purchase_timestamp,'%Y-%m') IN('2017-10','2017-11','2018-02','2018-03','2018-06','2018-08') GROUP BY 1,2 ORDER BY 2,1;
-- ===== explore8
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

-- size of each data correction
SELECT count(*)-(SELECT count(*) FROM (SELECT DISTINCT * FROM items)) dup_rows, sum(price) raw_sales,(SELECT sum(price) FROM c_items) clean_sales,sum(freight_value) raw_freight,(SELECT sum(freight_value) FROM c_items) clean_freight FROM items;
SELECT count(*) sc_rows FROM c_items JOIN orders USING(order_id) WHERE seller_state='SC' AND order_purchase_timestamp>='2018-06-01';
SELECT count(*) FILTER(delivered_at<>order_delivered_customer_date) rj_changed,count(*) FILTER(order_delivered_customer_date<order_purchase_timestamp) impossible, avg((order_delivered_customer_date::date>order_estimated_delivery_date::date)::int) FILTER(is_del) raw_late_rj, avg(late::int) FILTER(is_del) clean_late_rj FROM c_orders WHERE customer_state='RJ';
SELECT count(*) reversed,avg(review_score) raw,avg(6-review_score) fixed FROM reviews WHERE review_creation_date>='2018-06-04' AND review_creation_date<'2018-06-25';
SELECT min(order_purchase_timestamp),max(order_purchase_timestamp) FROM orders;
