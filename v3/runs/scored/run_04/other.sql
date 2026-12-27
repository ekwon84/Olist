-- Exploratory queries run while scoping the findings
-- Part A
SELECT order_status, COUNT(*) n FROM orders GROUP BY 1 ORDER BY 2 DESC;
SELECT MIN(order_purchase_timestamp), MAX(order_purchase_timestamp), COUNT(*) FROM orders;
SELECT COUNT(*) orders_n, COUNT(DISTINCT order_id) d FROM orders;
SELECT COUNT(*) n, COUNT(DISTINCT customer_id) c, COUNT(DISTINCT customer_unique_id) cu FROM customers;
SELECT COUNT(*) FROM orders o LEFT JOIN customers c USING(customer_id) WHERE c.customer_id IS NULL;
SELECT review_score, COUNT(*) FROM reviews GROUP BY 1 ORDER BY 1;
SELECT COUNT(DISTINCT order_id) FROM reviews;
SELECT payment_type, COUNT(*), ROUND(SUM(payment_value),0) FROM payments GROUP BY 1 ORDER BY 3 DESC;
SELECT COUNT(*) FROM items; SELECT COUNT(*) FROM payments; SELECT COUNT(*) FROM reviews;
SELECT COUNT(*) FROM products; SELECT COUNT(*) FROM sellers; SELECT COUNT(*) FROM categories;

-- Part B
WITH d AS (
 SELECT o.order_id, o.customer_id, o.order_status,
  o.order_purchase_timestamp p, o.order_delivered_customer_date del, o.order_estimated_delivery_date est
 FROM orders o WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL)
SELECT
 CASE WHEN del > est THEN 'late' ELSE 'on_time' END AS timing,
 COUNT(*) orders,
 ROUND(AVG(r.review_score),2) avg_score,
 ROUND(100.0*AVG(CASE WHEN r.review_score<=2 THEN 1 ELSE 0 END),1) pct_1_2
FROM d LEFT JOIN reviews r USING(order_id)
GROUP BY 1;
SELECT COUNT(*) FILTER (WHERE order_delivered_customer_date IS NULL) null_del, COUNT(*) FILTER (WHERE order_delivered_customer_date > order_estimated_delivery_date) late_n, COUNT(*) FILTER (WHERE order_status='delivered') delivered_n FROM orders;
SELECT strftime(order_purchase_timestamp,'%Y-%m') m, COUNT(*) n FROM orders GROUP BY 1 ORDER BY 1;

-- Part C
SELECT c.customer_state st, COUNT(*) delivered,
 ROUND(100.0*AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END),1) late_pct,
 ROUND(AVG(DATE_DIFF('day', o.order_purchase_timestamp, o.order_delivered_customer_date)),1) avg_days
FROM orders o JOIN customers c USING(customer_id)
WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1 ORDER BY late_pct DESC;
SELECT ROUND(AVG(freight_value/NULLIF(price,0)),3) freight_ratio, ROUND(SUM(freight_value)/SUM(price),3) agg_ratio, ROUND(SUM(price),0) rev, ROUND(SUM(freight_value),0) fr FROM items;

-- Part D
WITH base AS (
 SELECT o.order_id, o.order_delivered_customer_date del, o.order_estimated_delivery_date est,
  c.customer_state cst, s.seller_state sst, s.seller_id, i.product_id
 FROM orders o JOIN customers c USING(customer_id)
 JOIN items i USING(order_id) JOIN sellers s USING(seller_id)
 WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL)
SELECT cst = 'RJ' AS to_rj, sst, COUNT(DISTINCT order_id) orders,
 ROUND(100.0*AVG(CASE WHEN del>est THEN 1 ELSE 0 END),1) late_pct
FROM base GROUP BY 1,2 HAVING COUNT(DISTINCT order_id) >= 300 ORDER BY late_pct DESC LIMIT 30;

-- Part E
SELECT c.customer_city, COUNT(*) n,
 ROUND(100.0*AVG(CASE WHEN o.order_delivered_customer_date>o.order_estimated_delivery_date THEN 1 ELSE 0 END),1) late_pct,
 ROUND(AVG(DATE_DIFF('day', o.order_estimated_delivery_date, o.order_delivered_customer_date)),1) avg_days_vs_est
FROM orders o JOIN customers c USING(customer_id)
WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL AND c.customer_state='RJ'
GROUP BY 1 HAVING COUNT(*)>=200 ORDER BY late_pct DESC;
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') m,
 COUNT(*) FILTER (WHERE c.customer_state='RJ') rj_n,
 ROUND(100.0*AVG(CASE WHEN c.customer_state='RJ' AND o.order_delivered_customer_date>o.order_estimated_delivery_date THEN 1 WHEN c.customer_state='RJ' THEN 0 END),1) rj_late,
 ROUND(100.0*AVG(CASE WHEN c.customer_state<>'RJ' AND o.order_delivered_customer_date>o.order_estimated_delivery_date THEN 1 WHEN c.customer_state<>'RJ' THEN 0 END),1) other_late
FROM orders o JOIN customers c USING(customer_id)
WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1 ORDER BY 1;

-- Part F
WITH k AS (SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) n FROM orders o JOIN customers c USING(customer_id) GROUP BY 1)
SELECT COUNT(*) customers, COUNT(*) FILTER (WHERE n>1) repeat_customers, ROUND(100.0*COUNT(*) FILTER (WHERE n>1)/COUNT(*),2) repeat_pct FROM k;
SELECT order_status, COUNT(*) n, MIN(order_purchase_timestamp) first_p, MAX(order_purchase_timestamp) last_p FROM orders WHERE order_status IN ('shipped','invoiced','processing','created','approved','canceled','unavailable') GROUP BY 1;
SELECT ROUND(SUM(i.price+i.freight_value),0) canc_value FROM orders o JOIN items i USING(order_id) WHERE o.order_status IN ('canceled','unavailable');
SELECT ROUND(SUM(price+freight_value),0) total_value, (SELECT ROUND(SUM(price+freight_value),0) FROM items) chk FROM items;
SELECT COUNT(*) FILTER (WHERE order_status='delivered' AND order_delivered_customer_date IS NULL) del_nodate FROM orders;
SELECT COUNT(*) FILTER (WHERE order_status IN ('shipped','invoiced','processing') AND order_purchase_timestamp < '2018-07-01') old_open FROM orders;
SELECT payment_installments, COUNT(*) n, ROUND(AVG(payment_value),1) avg_val FROM payments WHERE payment_type='credit_card' GROUP BY 1 ORDER BY 1;

-- Part G
WITH t AS (SELECT SUM(price+freight_value) tot FROM items)
SELECT COALESCE(cat.product_category_name_english,'unknown') cat, COUNT(*) items, ROUND(SUM(i.price),0) gmv, ROUND(100*SUM(i.price)/t.tot,1) share_pct,
 ROUND(SUM(i.freight_value)/SUM(i.price),2) freight_ratio
FROM items i CROSS JOIN t LEFT JOIN products p USING(product_id) LEFT JOIN categories cat ON cat.product_category_name=p.product_category_name
GROUP BY 1,t.tot ORDER BY gmv DESC LIMIT 12;
WITH s AS (SELECT seller_id, SUM(price) gmv, COUNT(*) n FROM items GROUP BY 1)
SELECT COUNT(*) sellers, ROUND(100.0*SUM(CASE WHEN rn<=10 THEN gmv END)/SUM(gmv),1) top10_share, ROUND(100.0*SUM(CASE WHEN rn<=100 THEN gmv END)/SUM(gmv),1) top100_share FROM (SELECT *, ROW_NUMBER() OVER (ORDER BY gmv DESC) rn FROM s);
WITH cs AS (SELECT r.order_id, AVG(r.review_score) sc FROM reviews r GROUP BY 1)
SELECT COALESCE(cat.product_category_name_english,'unknown') cat, COUNT(DISTINCT i.order_id) orders, ROUND(AVG(cs.sc),2) avg_score
FROM items i LEFT JOIN cs ON cs.order_id=i.order_id LEFT JOIN products p USING(product_id) LEFT JOIN categories cat ON cat.product_category_name=p.product_category_name
GROUP BY 1 HAVING COUNT(DISTINCT i.order_id)>=500 ORDER BY avg_score ASC LIMIT 8;
SELECT c.customer_state, ROUND(SUM(i.freight_value)/SUM(i.price),3) freight_ratio, ROUND(AVG(i.freight_value),2) avg_freight
FROM items i JOIN orders o USING(order_id) JOIN customers c USING(customer_id) GROUP BY 1 ORDER BY freight_ratio DESC LIMIT 8;
