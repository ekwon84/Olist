-- Data profile
SELECT table_name, string_agg(column_name||' '||data_type, '; ') cols FROM information_schema.columns GROUP BY 1;
SELECT (SELECT count(*) FROM customers) c,(SELECT count(*) FROM geolocation) g,(SELECT count(*) FROM items) i,(SELECT count(*) FROM payments) p,(SELECT count(*) FROM reviews) r,(SELECT count(*) FROM orders) o,(SELECT count(*) FROM products) pr,(SELECT count(*) FROM sellers) s,(SELECT count(*) FROM categories) ca;
SELECT order_status,count(*),min(order_purchase_timestamp),max(order_purchase_timestamp) FROM orders GROUP BY 1;
SELECT strftime(order_purchase_timestamp::timestamp,'%Y-%m') m,count(*) n,count(*) filter(where order_status='delivered') d FROM orders GROUP BY 1 ORDER BY 1;
SUMMARIZE orders; SUMMARIZE items; SUMMARIZE payments; SUMMARIZE reviews; SUMMARIZE customers; SUMMARIZE products; SUMMARIZE sellers;
SELECT * FROM orders LIMIT 3;
-- ==== q2: exploration ====
-- Data quality: duplicates
SELECT count(*), count(distinct (order_id,order_item_id)) k, (select count(*) from (select distinct * from items)) full_distinct FROM items;
SELECT strftime(order_purchase_timestamp,'%Y-%m') m, count(*) n, count(*)-count(distinct (i.order_id,order_item_id)) dup, sum(price) FROM items i JOIN orders USING(order_id) GROUP BY 1 ORDER BY 1;
SELECT seller_id,count(*)-count(distinct (order_id,order_item_id)) dup,count(*) n FROM items GROUP BY 1 ORDER BY 2 DESC LIMIT 8;
SELECT 'ord' t,count(*)-count(distinct order_id) FROM orders UNION ALL SELECT 'cust',count(*)-count(distinct customer_id) FROM customers UNION ALL SELECT 'sell',count(*)-count(distinct seller_id) FROM sellers UNION ALL SELECT 'prod',count(*)-count(distinct product_id) FROM products UNION ALL SELECT 'pay',count(*)-count(distinct (order_id,payment_sequential)) FROM payments UNION ALL SELECT 'rev',count(*)-count(distinct (review_id,order_id)) FROM reviews UNION ALL SELECT 'revorder',count(*)-count(distinct order_id) FROM reviews;
-- freight outliers
SELECT width_bucket_f, count(*), min(freight_value),max(freight_value) FROM (SELECT *,CASE WHEN freight_value=0 THEN 0 WHEN freight_value<100 THEN 1 WHEN freight_value<410 THEN 2 WHEN freight_value<1000 THEN 3 ELSE 4 END width_bucket_f FROM items) GROUP BY 1 ORDER BY 1;
SELECT strftime(order_purchase_timestamp,'%Y-%m') m, seller_state, count(*), median(freight_value) FROM items JOIN orders USING(order_id) JOIN sellers USING(seller_id) WHERE freight_value>410 GROUP BY 1,2 ORDER BY 3 DESC LIMIT 15;
SELECT seller_id,count(*) FROM items WHERE freight_value>410 GROUP BY 1 ORDER BY 2 DESC LIMIT 5;
-- date order
SELECT count(*) filter(where order_delivered_customer_date<order_purchase_timestamp) deliv_before_purch, count(*) filter(where order_delivered_customer_date<order_delivered_carrier_date) deliv_before_carrier, count(*) filter(where order_delivered_carrier_date<order_purchase_timestamp) carr_before, count(*) filter(where order_status='delivered' and order_delivered_customer_date is null) nul FROM orders;
SELECT customer_state,count(*), min(date_diff('day',order_purchase_timestamp,order_delivered_customer_date)), max(date_diff('day',order_purchase_timestamp,order_delivered_customer_date)) FROM orders JOIN customers USING(customer_id) WHERE order_delivered_customer_date<order_purchase_timestamp GROUP BY 1 ORDER BY 2 DESC;
SELECT * FROM orders WHERE order_delivered_customer_date<order_purchase_timestamp LIMIT 8;
-- review scores by month, late
SELECT strftime(order_purchase_timestamp,'%Y-%m') m, avg(review_score) s, avg((order_delivered_customer_date::date>order_estimated_delivery_date::date)::int) late, avg(date_diff('day',order_purchase_timestamp,order_delivered_customer_date)) dd, avg(date_diff('day',order_purchase_timestamp,order_estimated_delivery_date)) promise FROM orders JOIN reviews USING(order_id) GROUP BY 1 ORDER BY 1;
-- state
SELECT customer_state, count(*) n, avg(review_score) s, avg((order_delivered_customer_date::date>order_estimated_delivery_date::date)::int) late, median(date_diff('day',order_purchase_timestamp,order_delivered_customer_date)) dd FROM orders JOIN customers USING(customer_id) LEFT JOIN reviews USING(order_id) GROUP BY 1 ORDER BY 2 DESC;
-- referential / payments vs items
SELECT count(*) FROM items ANTI JOIN orders USING(order_id);
SELECT count(*) FROM items ANTI JOIN sellers USING(seller_id);
SELECT count(*) FROM items ANTI JOIN products USING(product_id);
SELECT count(*) FROM orders ANTI JOIN items USING(order_id);
WITH i AS (SELECT order_id,sum(price) p, sum(freight_value) f FROM (SELECT distinct * FROM items) GROUP BY 1), p AS (SELECT order_id,sum(payment_value) v FROM payments GROUP BY 1)
SELECT count(*),sum(p),sum(f),sum(v),count(*) filter(where abs(p+f-v)>1) mism, count(*) filter(where p-v>1) price_gt_pay FROM i JOIN p USING(order_id);
SELECT payment_type,count(*),sum(payment_value),avg(payment_installments) FROM payments GROUP BY 1;
-- top sellers
WITH i AS (SELECT distinct * FROM items)
SELECT seller_id, seller_state, count(*) n, count(distinct i.order_id) o, sum(price) gmv, avg(review_score) s, avg((order_delivered_customer_date::date>order_estimated_delivery_date::date)::int) late, min(order_purchase_timestamp), max(order_purchase_timestamp) FROM i JOIN sellers USING(seller_id) JOIN orders USING(order_id) LEFT JOIN reviews USING(order_id) GROUP BY 1,2 ORDER BY 5 DESC LIMIT 25;
WITH i AS (SELECT distinct * FROM items)
SELECT coalesce(product_category_name_english,product_category_name) c, count(*) n, sum(price) gmv, avg(review_score) s, sum(freight_value) filter(where freight_value<410)/sum(price) filter(where freight_value<410) fr, avg((order_delivered_customer_date::date>order_estimated_delivery_date::date)::int) late FROM i JOIN products USING(product_id) LEFT JOIN categories USING(product_category_name) JOIN orders USING(order_id) LEFT JOIN reviews USING(order_id) GROUP BY 1 ORDER BY 3 DESC;
-- ==== q3: exploration ====
-- Review dip
SELECT date_trunc('week',review_creation_date) w,count(*),avg(review_score),count(*) filter(where review_score=1) s1,count(*) filter(where review_score=2) s2,count(*) filter(where review_score=3) s3,count(*) filter(where review_score=4) s4,count(*) filter(where review_score=5) s5 FROM reviews WHERE review_creation_date BETWEEN '2018-04-15' AND '2018-08-01' GROUP BY 1 ORDER BY 1;
SELECT review_creation_date::date d,count(*),avg(review_score) FROM reviews WHERE review_creation_date BETWEEN '2018-05-20' AND '2018-07-08' GROUP BY 1 ORDER BY 1;
SELECT payment_type, seller_state='SP' sp, customer_state in ('SP') csp, count(*),avg(review_score) FROM reviews r JOIN orders USING(order_id) JOIN customers USING(customer_id) JOIN (select order_id,any_value(payment_type) payment_type from payments group by 1) USING(order_id) JOIN (select order_id,any_value(seller_state) seller_state from items join sellers using(seller_id) group by 1) USING(order_id) WHERE review_creation_date>='2018-06-01' and review_creation_date<'2018-07-01' GROUP BY 1,2,3 ORDER BY 4 desc;
SELECT review_score,review_comment_message FROM reviews WHERE review_creation_date BETWEEN '2018-06-05' AND '2018-06-25' AND length(review_comment_message)>15 ORDER BY review_id LIMIT 40;
-- comment words vs score
SELECT strftime(review_creation_date,'%Y-%m') m, avg(review_score) filter(where lower(review_comment_message) similar to '.*(excelente|recomendo|ótimo|otimo|adorei).*' and not lower(review_comment_message) similar to '.*não recomendo.*') pos, avg(review_score) filter(where lower(review_comment_message) similar to '.*(não recebi|nao recebi|péssimo|defeito).*') neg, count(*) FROM reviews GROUP BY 1 ORDER BY 1;
-- Seller b7c0
SELECT strftime(order_purchase_timestamp,'%Y-%m') m,count(*),sum(price),avg(review_score),count(distinct product_id) FROM (select distinct * from items) JOIN orders USING(order_id) left join reviews using(order_id) WHERE seller_id='b7c0d25e91fa4e6c8a3f5d1720e94b68' GROUP BY 1 ORDER BY 1;
SELECT * FROM sellers WHERE seller_id IN ('b7c0d25e91fa4e6c8a3f5d1720e94b68');
SELECT a.seller_id,s.seller_state,seller_city,seller_zip_code_prefix,count(*),min(shipping_limit_date),max(shipping_limit_date) FROM items a JOIN sellers s USING(seller_id) WHERE product_id IN (SELECT product_id FROM items WHERE seller_id='b7c0d25e91fa4e6c8a3f5d1720e94b68') GROUP BY 1,2,3,4 ORDER BY 5 DESC LIMIT 8;
-- RJ dates
SELECT day(order_delivered_customer_date)<=12 d12, count(*), count(*) filter(where order_delivered_customer_date<order_delivered_carrier_date) bad, strftime(order_purchase_timestamp,'%Y') y, min(order_purchase_timestamp),max(order_purchase_timestamp) FROM orders JOIN customers USING(customer_id) WHERE customer_state='RJ' AND order_delivered_customer_date IS NOT NULL GROUP BY 1,4 ORDER BY 4,1;
-- RJ with fix, all day<=12 swapped
CREATE TEMP MACRO sw(t) AS CASE WHEN day(t)<=12 THEN make_timestamp(year(t),day(t),month(t),hour(t),minute(t),second(t)) ELSE t END;
SELECT count(*), count(*) filter(where sw(order_delivered_customer_date)<order_delivered_carrier_date) bad_after, avg((sw(order_delivered_customer_date)::date>order_estimated_delivery_date::date)::int) late_all_sw, avg((order_delivered_customer_date::date>order_estimated_delivery_date::date)::int) raw, avg((order_delivered_customer_date::date>order_estimated_delivery_date::date)::int) filter(where day(order_delivered_customer_date)>12) untouched, max(date_diff('day',order_purchase_timestamp,sw(order_delivered_customer_date))) mx, avg(date_diff('day',order_purchase_timestamp,sw(order_delivered_customer_date))) FROM orders JOIN customers USING(customer_id) WHERE customer_state='RJ' AND order_status='delivered';
SELECT month(order_delivered_customer_date) m, day(order_delivered_customer_date)<=12 l, count(*) FROM orders JOIN customers USING(customer_id) WHERE customer_state='RJ' AND year(order_delivered_customer_date)=2018 GROUP BY 1,2 ORDER BY 1,2;
-- SC freight
SELECT strftime(order_purchase_timestamp,'%Y-%m') m, min(freight_value),median(freight_value),count(*),count(*) filter(where freight_value>410),min(order_purchase_timestamp) filter (where freight_value>410) FROM items JOIN orders USING(order_id) JOIN sellers USING(seller_id) WHERE seller_state='SC' AND order_purchase_timestamp>='2018-03-01' GROUP BY 1 ORDER BY 1;
-- dup orders vs payments
SELECT count(distinct i.order_id), sum(price+freight_value) FROM items i JOIN orders USING(order_id) WHERE strftime(order_purchase_timestamp,'%Y-%m')='2018-05';
SELECT strftime(order_purchase_timestamp,'%Y-%m') m,sum(payment_value) FROM payments JOIN orders USING(order_id) GROUP BY 1 ORDER BY 1;
-- ==== q4: exploration ====
-- inversion boundary: by answer date vs creation date vs purchase date, using clearly praising comments
CREATE TEMP TABLE rp AS SELECT r.*, order_purchase_timestamp pt, regexp_matches(lower(review_comment_message),'(excelente|adorei|ótimo|otimo|amei|parabéns|antes do prazo)') AND NOT regexp_matches(lower(review_comment_message),'(não|nao|mas |porém)') pos FROM reviews r JOIN orders USING(order_id);
SELECT 'answer' k, review_answer_timestamp::date d, avg(review_score) s, count(*) n FROM rp WHERE pos AND review_answer_timestamp BETWEEN '2018-05-28' AND '2018-07-04' GROUP BY 2 ORDER BY 2;
SELECT 'create' k, review_creation_date::date d, avg(review_score) s, count(*) n, min(review_score),max(review_score) FROM rp WHERE pos AND review_creation_date BETWEEN '2018-05-26' AND '2018-07-04' GROUP BY 2 ORDER BY 2;
SELECT 'purchase' k, pt::date d, avg(review_score) s, count(*) n FROM rp WHERE pos AND pt BETWEEN '2018-05-05' AND '2018-07-04' GROUP BY 2 ORDER BY 2;
SELECT order_purchase_timestamp,price,freight_value FROM items JOIN orders USING(order_id) JOIN sellers USING(seller_id) WHERE seller_state='SC' AND order_purchase_timestamp>='2018-06-01' AND freight_value<768;
SELECT min(freight_value), count(*) filter(where freight_value<>round(freight_value)) FROM items JOIN orders USING(order_id) JOIN sellers USING(seller_id) WHERE seller_state='SC' AND order_purchase_timestamp>='2018-06-01';
-- shared products between old and new id
WITH a AS (SELECT distinct product_id FROM items WHERE seller_id='4869f7a5dfa277a7dca6462dcf3b52b2'), b AS (SELECT distinct product_id FROM items WHERE seller_id='b7c0d25e91fa4e6c8a3f5d1720e94b68') SELECT (select count(*) from a),(select count(*) from b),(select count(*) from a join b using(product_id));
-- other seller-id changes: same zip, non overlapping, shared products
WITH s AS (SELECT seller_id,min(order_purchase_timestamp) mn,max(order_purchase_timestamp) mx,count(*) n FROM items JOIN orders USING(order_id) GROUP BY 1)
SELECT a.seller_id,b.seller_id,a.mx,b.mn,a.n,b.n,count(distinct i.product_id) FROM s a JOIN sellers sa ON sa.seller_id=a.seller_id JOIN sellers sb ON sb.seller_zip_code_prefix=sa.seller_zip_code_prefix JOIN s b ON b.seller_id=sb.seller_id AND b.mn>a.mx JOIN items i ON i.seller_id=a.seller_id JOIN items j ON j.seller_id=b.seller_id AND j.product_id=i.product_id GROUP BY ALL ORDER BY 7 DESC LIMIT 5;
-- ==== cleaned layer and exploration ====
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

SELECT strftime(order_purchase_timestamp,'%Y-%m') m,count(*) n,avg(score) s,avg(late::int) late,avg(days) d, avg(date_diff('day',order_purchase_timestamp,order_estimated_delivery_date)) prom, avg(date_diff('hour',order_purchase_timestamp,order_delivered_carrier_date))/24 sell, avg(date_diff('hour',order_delivered_carrier_date,dlv))/24 carr FROM o LEFT JOIN r USING(order_id) WHERE order_status='delivered' GROUP BY 1 ORDER BY 1;
SELECT CASE WHEN dlv IS NULL THEN 'not delivered' WHEN days_late<=-1 THEN 'a early' WHEN days_late<=0 THEN 'b on day' WHEN days_late<=3 THEN 'c 1-3' WHEN days_late<=7 THEN 'd 4-7' ELSE 'e 8+' END b,count(*) n,avg(score),avg((score<=2)::int) bad, sum((score<=2)::int) nb FROM o JOIN r USING(order_id) GROUP BY 1 ORDER BY 1;
SELECT late,count(*),avg(score),avg((score<=2)::int),sum((score<=2)::int) FROM o JOIN r USING(order_id) WHERE order_status='delivered' GROUP BY 1;
SELECT count(*) items_n, sum(price),sum(freight),sum(freight)/sum(price) FROM i;
-- cause of lateness
WITH l AS (SELECT order_id,max(shipping_limit_date) lim FROM i GROUP BY 1)
SELECT late, count(*), avg((order_delivered_carrier_date>lim)::int) seller_missed, avg(date_diff('hour',order_purchase_timestamp,order_delivered_carrier_date)/24.0) sd, avg(date_diff('hour',order_delivered_carrier_date,dlv)/24.0) cd FROM o JOIN l USING(order_id) WHERE order_status='delivered' GROUP BY 1;
WITH l AS (SELECT order_id,max(shipping_limit_date) lim FROM i GROUP BY 1)
SELECT order_delivered_carrier_date>lim miss, count(*), avg(late::int) FROM o JOIN l USING(order_id) WHERE order_status='delivered' GROUP BY 1;
SELECT customer_state,count(*) n,avg(late::int),sum(late::int),median(days),avg(score) FROM o LEFT JOIN r USING(order_id) WHERE order_status='delivered' GROUP BY 1 ORDER BY 2 DESC;
-- repeats
SELECT count(*), avg((n>1)::int), sum((n>1)::int) FROM (SELECT customer_unique_id,count(*) n FROM o GROUP BY 1);
WITH f AS (SELECT customer_unique_id, order_id, order_purchase_timestamp t, late, row_number() over(partition by customer_unique_id order by order_purchase_timestamp,order_id) rn, lead(order_purchase_timestamp) over(partition by customer_unique_id order by order_purchase_timestamp,order_id) nx FROM o)
SELECT strftime(t,'%Y-%m') m,count(*),avg((nx<=t+interval 180 day)::int) filter(where true) rr, avg(coalesce((nx<=t+interval 180 day),false)::int) r180, avg(coalesce((nx<=t+interval 180 day),false)::int) filter(where late) lr, avg(coalesce((nx<=t+interval 180 day and nx>t+interval 1 day),false)::int) r180nosame FROM f WHERE rn=1 GROUP BY 1 ORDER BY 1;
SELECT CASE WHEN score<=2 THEN 'bad' WHEN score<4 THEN 'mid' ELSE 'good' END b,late,count(*),avg((nx is not null)::int) FROM (SELECT *,row_number() over w rn, lead(order_id) over w nx FROM o JOIN r USING(order_id) window w as (partition by customer_unique_id order by order_purchase_timestamp,order_id)) WHERE rn=1 GROUP BY 1,2 ORDER BY 1,2;
-- basket
WITH b AS (SELECT order_id,count(*) n,count(distinct seller_id) s,count(distinct product_id) p FROM i GROUP BY 1)
SELECT least(s,2) sellers, least(n,3) items, count(*), avg(score),avg((score<=2)::int),avg(late::int) FROM b JOIN o USING(order_id) JOIN r USING(order_id) WHERE order_status='delivered' GROUP BY 1,2 ORDER BY 1,2;
-- concentration
WITH s AS (SELECT seller_id,sum(price) g,count(distinct order_id) n FROM i GROUP BY 1), k AS (SELECT *,row_number() over(order by g desc) rk, sum(g) over() t, count(*) over() c FROM s)
SELECT c, sum(g) filter(where rk<=10)/any_value(t) t10, sum(g) filter(where rk<=c*0.01)/any_value(t) p1, sum(g) filter(where rk<=c*0.1)/any_value(t) p10, sum(g) filter(where rk<=c*0.2)/any_value(t) p20, count(*) filter(where n<10) lt10, sum(g) filter(where n<10)/any_value(t) FROM k GROUP BY c;
SELECT seller_id,sum(price) g,count(distinct i.order_id) n, avg(score) s, avg(late::int) late, avg((score<=2)::int) bad FROM i JOIN o USING(order_id) LEFT JOIN r USING(order_id) GROUP BY 1 ORDER BY 2 DESC LIMIT 12;
SELECT seller_id,sum(price) g,count(distinct i.order_id) n, avg(score) s, avg(late::int) late, avg((score<=2)::int) bad FROM i JOIN o USING(order_id) LEFT JOIN r USING(order_id) GROUP BY 1 HAVING n>=100 ORDER BY s LIMIT 20;
-- category
SELECT coalesce(product_category_name_english,product_category_name,'none') c,count(*) n,sum(price) g,avg(score) s,avg((score<=2)::int) bad, avg((score<=2)::int) filter(where not late) bad_ontime, sum(freight)/sum(price) fr FROM i JOIN products USING(product_id) LEFT JOIN categories USING(product_category_name) JOIN o USING(order_id) LEFT JOIN r USING(order_id) GROUP BY 1 HAVING n>800 ORDER BY g DESC;
-- half years
SELECT CASE WHEN order_purchase_timestamp<'2017-01-01' THEN '16' WHEN order_purchase_timestamp<'2017-09-01' THEN '17 Jan-Aug' WHEN order_purchase_timestamp<'2018-01-01' THEN '17 sep-dec' WHEN order_purchase_timestamp<'2018-09-01' THEN '18 Jan-Aug' ELSE 'z' END p,count(distinct order_id),sum(price) FROM i JOIN o USING(order_id) GROUP BY 1 ORDER BY 1;
SELECT strftime(order_purchase_timestamp,'%Y-%m') m, sum(price),count(distinct order_id),count(distinct seller_id) FROM i JOIN o USING(order_id) GROUP BY 1 ORDER BY 1;
-- freight by region & installments
SELECT customer_state=seller_state same,count(*),sum(freight)/sum(price),avg(freight),avg(late::int),median(days) FROM i JOIN o USING(order_id) GROUP BY 1;
SELECT payment_type, CASE WHEN payment_installments<=1 THEN '1' WHEN payment_installments<=3 THEN '2-3' WHEN payment_installments<=6 THEN '4-6' ELSE '7+' END k,count(*),avg(payment_value),median(payment_value),sum(payment_value)/(select sum(payment_value) from payments) sh FROM payments GROUP BY 1,2 ORDER BY 1,2;


-- multi item: missing-parcel comments, on-time only
WITH b AS (SELECT order_id,count(*) n,count(distinct seller_id) s FROM i GROUP BY 1), c AS (SELECT order_id, bool_or(regexp_matches(lower(review_comment_message),'(apenas|só recebi|so recebi|somente|falt|só veio|so veio|parte d|restante|outro produto|metade|incomplet)')) miss, count(review_comment_message) nc FROM reviews GROUP BY 1)
SELECT CASE WHEN s>1 THEN '3 multi-seller' WHEN n>1 THEN '2 multi-item one seller' ELSE '1 single' END g,count(*) n,avg(score),avg((score<=2)::int) bad,sum((score<=2)::int) nb, avg(coalesce(miss,false)::int) filter(where nc>0 and score<=2) missing_share_of_bad_comments, count(*) filter(where nc>0 and score<=2) FROM b JOIN o USING(order_id) JOIN r USING(order_id) JOIN c USING(order_id) WHERE order_status='delivered' AND not late GROUP BY 1 ORDER BY 1;
-- review sent before delivery?
WITH b AS (SELECT order_id,count(distinct seller_id) s,count(*) n FROM i GROUP BY 1)
SELECT s>1 ms,n>1 mi,count(*),avg((review_creation_date<dlv)::int) FROM reviews JOIN o USING(order_id) JOIN b USING(order_id) WHERE order_status='delivered' GROUP BY 1,2;
-- same: distinct products vs quantity
WITH b AS (SELECT order_id,count(*) n,count(distinct seller_id) s,count(distinct product_id) p,sum(price) v FROM i GROUP BY 1)
SELECT n>1 mi, count(*), sum(v)/sum(sum(v)) over () sh, count(*)/sum(count(*)) over () FROM b GROUP BY 1;
-- RJ by month
SELECT strftime(order_purchase_timestamp,'%Y-%m') m, avg(late::int) filter(where customer_state='RJ') rj, avg(late::int) filter(where customer_state='SP') sp, avg(late::int) filter(where customer_state not in('SP','RJ')) oth FROM o WHERE order_status='delivered' GROUP BY 1 ORDER BY 1;
SELECT strftime(order_purchase_timestamp,'%Y-%m') in ('2017-11','2018-02','2018-03') pk,count(*),sum(late::int),avg(late::int) FROM o WHERE order_status='delivered' GROUP BY 1;
-- promise vs actual: RJ vs others
SELECT customer_state,avg(date_diff('day',order_purchase_timestamp,order_estimated_delivery_date)) prom,avg(days),quantile_cont(days,.9) FROM o WHERE order_status='delivered' AND customer_state IN('SP','RJ','MG','PR','RS','BA') GROUP BY 1;
-- growth
SELECT CASE WHEN order_purchase_timestamp<'2018-06-01' THEN 'Jan-May' ELSE 'Jun-Jul' END p, sum(price)/count(distinct strftime(order_purchase_timestamp,'%m')) pm, count(distinct i.order_id)/count(distinct strftime(order_purchase_timestamp,'%m')) opm, sum(price)/count(distinct i.order_id) aov FROM i JOIN o USING(order_id) WHERE order_purchase_timestamp>='2018-01-01' AND order_purchase_timestamp<'2018-08-01' GROUP BY 1;
WITH f AS (SELECT seller_id,min(order_purchase_timestamp) ft FROM i JOIN o USING(order_id) GROUP BY 1)
SELECT strftime(order_purchase_timestamp,'%Y-%m') m, sum(price) g, count(distinct seller_id) s, sum(price)/count(distinct seller_id) per, sum(price) filter(where ft<'2018-01-01') old, sum(price) filter(where ft>='2018-01-01') new, count(distinct seller_id) filter(where ft<'2018-01-01') olds,count(distinct seller_id) filter(where ft>='2018-01-01') news FROM i JOIN o USING(order_id) JOIN f USING(seller_id) WHERE order_purchase_timestamp>='2017-10-01' GROUP BY 1 ORDER BY 1;
SELECT max(order_purchase_timestamp) FROM o WHERE order_status='delivered';
-- weak sellers
SELECT seller_id, seller_city,count(distinct i.order_id) n,sum(price) g FROM i JOIN sellers USING(seller_id) WHERE seller_id in('7c67e1448b00f6e969d365cea6b010ab','1ca7077d890b907f89be8c954a02686a','2eb70248d66e0e3ef83659f71b244378') GROUP BY 1,2;
SELECT coalesce(product_category_name_english,'none') c,seller_id='7c67e1448b00f6e969d365cea6b010ab' x,count(distinct i.order_id) n,sum(price) g,avg(score),avg((score<=2)::int) FROM i JOIN products USING(product_id) LEFT JOIN categories USING(product_category_name) LEFT JOIN r USING(order_id) WHERE product_category_name_english='office_furniture' OR seller_id='7c67e1448b00f6e969d365cea6b010ab' GROUP BY 1,2 ORDER BY n DESC;
WITH so AS (SELECT DISTINCT seller_id,order_id FROM i), s AS (SELECT seller_id,count(*) n,avg((score<=2)::int) bad,sum((score<=2)::int) nb,avg((score<=2)::int) filter(where not late) bad_ot FROM so JOIN o USING(order_id) JOIN r USING(order_id) GROUP BY 1), g AS (SELECT seller_id,sum(price) g FROM i GROUP BY 1)
SELECT CASE WHEN n<100 THEN 'small' WHEN bad>=0.25 THEN 'weak' ELSE 'ok' END k,count(*),sum(n) n,sum(nb) nb,sum(nb)/sum(n) bad,sum(g) g,sum(g)/sum(sum(g)) over() sh FROM s JOIN g USING(seller_id) GROUP BY 1;
WITH so AS (SELECT DISTINCT seller_id,order_id FROM i)
SELECT seller_id,count(*) n,avg((score<=2)::int) bad,avg((score<=2)::int) filter(where not late) bad_ot, avg(score) FROM so JOIN o USING(order_id) JOIN r USING(order_id) GROUP BY 1 HAVING n>=100 AND bad>=0.25 ORDER BY n DESC;
-- 7c67 comments
SELECT review_score,review_comment_message FROM reviews WHERE length(review_comment_message)>30 AND review_score<=2 AND review_creation_date NOT BETWEEN '2018-06-04' AND '2018-06-24' AND order_id IN(SELECT order_id FROM i WHERE seller_id='7c67e1448b00f6e969d365cea6b010ab') ORDER BY review_id LIMIT 25;
-- repeat, first orders with 180 days of follow-up
WITH f AS (SELECT customer_unique_id,order_purchase_timestamp t,late,score,row_number() over w rn,lead(order_purchase_timestamp) over w nx FROM o LEFT JOIN r USING(order_id) WINDOW w AS (PARTITION BY customer_unique_id ORDER BY order_purchase_timestamp,order_id))
SELECT CASE WHEN score<=2 THEN 'bad' WHEN score>=4 THEN 'good' ELSE 'mid/none' END k,count(*),avg(coalesce(nx<=t+interval 180 day,false)::int) FROM f WHERE rn=1 AND t>='2017-01-01' AND t<'2018-03-01' GROUP BY ROLLUP(1);
WITH f AS (SELECT customer_unique_id,order_purchase_timestamp t,late,row_number() over w rn,lead(order_purchase_timestamp) over w nx FROM o WINDOW w AS (PARTITION BY customer_unique_id ORDER BY order_purchase_timestamp,order_id))
SELECT late,count(*),avg(coalesce(nx<=t+interval 180 day,false)::int) FROM f WHERE rn=1 AND t>='2017-01-01' AND t<'2018-03-01' GROUP BY 1;
WITH f AS (SELECT row_number() over w rn,order_id,sum(payment) over () x,payment FROM (SELECT o.*,p payment FROM o JOIN (select order_id,sum(price) p from i group by 1) USING(order_id)) WINDOW w AS (PARTITION BY customer_unique_id ORDER BY order_purchase_timestamp,order_id)) SELECT rn>1,sum(payment)/any_value(x) FROM f GROUP BY 1;
WITH f AS (SELECT customer_unique_id,order_id,order_purchase_timestamp t,row_number() over w rn,lead(order_purchase_timestamp) over w nx FROM o WINDOW w AS (PARTITION BY customer_unique_id ORDER BY order_purchase_timestamp,order_id)), c AS (SELECT order_id,any_value(product_category_name) c FROM i JOIN products USING(product_id) GROUP BY 1)
SELECT c,count(*) n,avg(coalesce(nx<=t+interval 180 day,false)::int) rr FROM f JOIN c USING(order_id) WHERE rn=1 AND t>='2017-01-01' AND t<'2018-03-01' GROUP BY 1 HAVING n>1000 ORDER BY 3 DESC;
-- ==== effect of data errors ====
-- Effect of each error on reported figures: raw vs corrected
SELECT 'May 2018 sales' k, (SELECT sum(price) FROM items JOIN orders USING(order_id) WHERE strftime(order_purchase_timestamp,'%Y-%m')='2018-05') raw, (SELECT sum(price) FROM i JOIN orders USING(order_id) WHERE strftime(order_purchase_timestamp,'%Y-%m')='2018-05') fixed
UNION ALL SELECT 'Review score, 4-24 June', (SELECT avg(review_score) FROM reviews WHERE review_creation_date BETWEEN '2018-06-04' AND '2018-06-24'), (SELECT avg(6-review_score) FROM reviews WHERE review_creation_date BETWEEN '2018-06-04' AND '2018-06-24')
UNION ALL SELECT 'Total freight', (SELECT sum(freight_value) FROM (SELECT DISTINCT * FROM items)), (SELECT sum(freight) FROM i)
UNION ALL SELECT 'RJ late rate', (SELECT avg((order_delivered_customer_date::date>order_estimated_delivery_date::date)::int) FROM orders JOIN customers USING(customer_id) WHERE customer_state='RJ' AND order_status='delivered'), (SELECT avg(late::int) FROM o WHERE customer_state='RJ' AND order_status='delivered');
SELECT count(*) reviews_affected FROM reviews WHERE review_creation_date BETWEEN '2018-06-04' AND '2018-06-24';
SELECT count(*) sc_lines FROM i JOIN orders USING(order_id) WHERE seller_state='SC' AND order_purchase_timestamp>='2018-06-01';
SELECT median(freight) sc_fixed_median FROM i JOIN orders USING(order_id) WHERE seller_state='SC' AND order_purchase_timestamp>='2018-06-01';
SELECT count(*) rj_swapped FROM orders JOIN customers USING(customer_id) WHERE customer_state='RJ' AND day(order_delivered_customer_date)<=12;
