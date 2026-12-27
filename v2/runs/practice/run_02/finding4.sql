-- Finding 4: orders with several items disappoint even on time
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

CREATE TEMP VIEW b AS SELECT order_id,count(*) n,count(distinct seller_id) s,sum(price) v FROM i GROUP BY 1;
-- 4a. on-time delivered orders; "missing" = low-score comment containing words such as only/missing/came incomplete (keyword match)
WITH c AS (SELECT order_id, bool_or(regexp_matches(lower(review_comment_message),'(apenas|só recebi|so recebi|somente|falt|só veio|so veio|parte d|restante|outro produto|metade|incomplet)')) miss, count(review_comment_message) nc FROM reviews GROUP BY 1)
SELECT CASE WHEN s>1 THEN '3 several sellers' WHEN n>1 THEN '2 several items, one seller' ELSE '1 single item' END g, count(*) orders, round(avg(score),2) score, round(100*avg((score<=2)::int),1) pct_low, round(100*sum((score<=2)::int)/sum(sum((score<=2)::int)) OVER (),1) share_of_low, round(100*avg(coalesce(miss,false)::int) FILTER (WHERE nc>0 AND score<=2),1) pct_low_comments_missing
FROM b JOIN o USING(order_id) JOIN r USING(order_id) JOIN c USING(order_id) WHERE order_status='delivered' AND NOT late GROUP BY 1 ORDER BY 1;
-- 4b. share of orders and sales
SELECT n>1 multi, count(*) orders, round(100*count(*)/sum(count(*)) OVER (),1) pct_orders, round(100*sum(v)/sum(sum(v)) OVER (),1) pct_sales FROM b GROUP BY 1;
