-- Finding 5: a few sellers cause outsized dissatisfaction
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

CREATE TEMP VIEW s AS SELECT seller_id,count(*) n,avg((score<=2)::int) low,avg((score<=2)::int) FILTER (WHERE NOT late) low_ontime,avg(score) score FROM (SELECT DISTINCT seller_id,order_id FROM i) JOIN o USING(order_id) JOIN r USING(order_id) GROUP BY 1;
CREATE TEMP VIEW g AS SELECT seller_id,sum(price) sales,rank() OVER (ORDER BY sum(price) DESC) rk FROM i GROUP BY 1;
-- 5a. sellers with 100+ reviewed orders and 25%+ low scores
SELECT seller_id,n,round(100*low,1) pct_low,round(100*low_ontime,1) pct_low_ontime,round(score,2) score,round(sales) sales,rk FROM s JOIN g USING(seller_id) WHERE n>=100 AND low>=0.25 ORDER BY sales DESC;
-- 5b. as a group against the other 100+ sellers
SELECT CASE WHEN n<100 THEN 'small' WHEN low>=0.25 THEN 'weak' ELSE 'other large' END k,count(*) sellers,round(100*sum(n*low)/sum(n),1) pct_low,round(sum(sales)) sales,round(100*sum(sales)/(SELECT sum(price) FROM i),1) pct_sales FROM s JOIN g USING(seller_id) GROUP BY 1;
-- 5c. office furniture: seller 7c67... vs the rest
SELECT seller_id='7c67e1448b00f6e969d365cea6b010ab' is_7c67, count(distinct i.order_id) orders, round(sum(price)) sales, round(100*sum(price)/sum(sum(price)) OVER (),1) pct_sales FROM i JOIN products USING(product_id) JOIN categories USING(product_category_name) WHERE product_category_name_english='office_furniture' GROUP BY 1;
-- 5d. a sample of its low-score comments
SELECT review_score,review_comment_message FROM reviews WHERE length(review_comment_message)>30 AND review_score<=2 AND review_creation_date NOT BETWEEN '2018-06-04' AND '2018-06-24' AND order_id IN (SELECT order_id FROM i WHERE seller_id='7c67e1448b00f6e969d365cea6b010ab') ORDER BY review_id LIMIT 25;
-- 5e. the largest seller, split across two IDs
SELECT i2.seller_id, round(sum(price)) sales, min(order_purchase_timestamp) first_order, max(order_purchase_timestamp) last_order FROM (SELECT DISTINCT * FROM items) i2 JOIN orders USING(order_id) WHERE i2.seller_id IN ('4869f7a5dfa277a7dca6462dcf3b52b2','b7c0d25e91fa4e6c8a3f5d1720e94b68') GROUP BY 1;
SELECT rk,seller_id,round(sales) sales FROM g ORDER BY rk LIMIT 5;
