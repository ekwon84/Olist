-- Exploratory and check queries run while building the brief (in run order).
-- A temporary table of de-duplicated items is created once here and reused below.
CREATE TEMP TABLE items_dd AS SELECT DISTINCT * FROM items;

-- ===== explore1 =====
SELECT 'orders' t, COUNT(*) n, COUNT(DISTINCT order_id) d FROM orders
UNION ALL SELECT 'items', COUNT(*), COUNT(DISTINCT order_id) FROM items
UNION ALL SELECT 'payments', COUNT(*), COUNT(DISTINCT order_id) FROM payments
UNION ALL SELECT 'reviews', COUNT(*), COUNT(DISTINCT review_id) FROM reviews
UNION ALL SELECT 'customers', COUNT(*), COUNT(DISTINCT customer_id) FROM customers
UNION ALL SELECT 'products', COUNT(*), COUNT(DISTINCT product_id) FROM products
UNION ALL SELECT 'sellers', COUNT(*), COUNT(DISTINCT seller_id) FROM sellers;

SELECT order_status, COUNT(*) n FROM orders GROUP BY 1 ORDER BY 2 DESC;

SELECT MIN(order_purchase_timestamp) mn, MAX(order_purchase_timestamp) mx FROM orders;

SELECT strftime(order_purchase_timestamp,'%Y-%m') ym, COUNT(*) n FROM orders GROUP BY 1 ORDER BY 1;

-- ===== explore2 =====
-- review score by delivery lateness
SELECT CASE WHEN o.order_delivered_customer_date IS NULL THEN 'not delivered'
 WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 'late'
 ELSE 'on time' END status, COUNT(*) n, ROUND(AVG(r.review_score),2) avg_score,
 ROUND(100.0*AVG(CASE WHEN r.review_score<=2 THEN 1 ELSE 0 END),1) pct_low
FROM orders o JOIN reviews r USING(order_id)
GROUP BY 1 ORDER BY 1;

-- repeat customers
SELECT n_orders, COUNT(*) customers FROM (SELECT c.customer_unique_id, COUNT(*) n_orders FROM orders o JOIN customers c USING(customer_id) GROUP BY 1) GROUP BY 1 ORDER BY 1;

-- payments by type
SELECT payment_type, COUNT(*) n, ROUND(SUM(payment_value),0) value, ROUND(AVG(payment_installments),2) avg_inst FROM payments GROUP BY 1 ORDER BY 3 DESC;

-- state concentration and delivery days
SELECT c.customer_state, COUNT(*) orders, ROUND(AVG(date_diff('day', o.order_purchase_timestamp, o.order_delivered_customer_date)),1) avg_days,
 ROUND(100.0*AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END),1) pct_late
FROM orders o JOIN customers c USING(customer_id) WHERE o.order_delivered_customer_date IS NOT NULL GROUP BY 1 ORDER BY orders DESC;

-- freight share by item price band
SELECT CASE WHEN price<50 THEN 'a <50' WHEN price<100 THEN 'b 50-100' WHEN price<200 THEN 'c 100-200' ELSE 'd 200+' END band,
 COUNT(*) n, ROUND(SUM(price),0) price_sum, ROUND(SUM(freight_value),0) freight_sum, ROUND(100*SUM(freight_value)/(SUM(price)+SUM(freight_value)),1) freight_pct
FROM items GROUP BY 1 ORDER BY 1;

-- ===== explore3 =====
-- not delivered by status
SELECT o.order_status, COUNT(*) n, ROUND(AVG(r.review_score),2) avg_score FROM orders o LEFT JOIN reviews r USING(order_id)
WHERE o.order_delivered_customer_date IS NULL GROUP BY 1 ORDER BY 2 DESC;

-- delivered-only: late share by year-month
SELECT strftime(order_purchase_timestamp,'%Y-%m') ym, COUNT(*) delivered,
 ROUND(100.0*AVG(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END),1) pct_late,
 ROUND(AVG(date_diff('day', order_purchase_timestamp, order_delivered_customer_date)),1) avg_days
FROM orders WHERE order_status='delivered' AND order_delivered_customer_date IS NOT NULL GROUP BY 1 ORDER BY 1;

-- GMV by month (items price + freight) 
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') ym, COUNT(DISTINCT o.order_id) orders, ROUND(SUM(i.price+i.freight_value),0) gmv
FROM orders o JOIN items i USING(order_id) WHERE o.order_status<>'canceled' GROUP BY 1 ORDER BY 1;

-- category performance top 10
SELECT COALESCE(c.product_category_name_english, p.product_category_name, 'unknown') cat, COUNT(DISTINCT i.order_id) orders, ROUND(SUM(i.price),0) revenue
FROM items i JOIN products p USING(product_id) LEFT JOIN categories c ON c.product_category_name=p.product_category_name
GROUP BY 1 ORDER BY 3 DESC LIMIT 10;

-- seller concentration
WITH s AS (SELECT seller_id, SUM(price) rev FROM items GROUP BY 1)
SELECT COUNT(*) sellers, ROUND(100*SUM(CASE WHEN rn<=10 THEN rev END)/SUM(rev),1) top10_share_pct,
 ROUND(100*SUM(CASE WHEN rn<=100 THEN rev END)/SUM(rev),1) top100_share_pct
FROM (SELECT seller_id, rev, ROW_NUMBER() OVER (ORDER BY rev DESC) rn FROM s) t;

-- ===== explore4 =====
-- price distribution by month: find the May 2018 jump
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') ym, COUNT(*) items, ROUND(AVG(i.price),1) avg_price, ROUND(MAX(i.price),0) max_price,
 ROUND(SUM(i.price),0) price_sum, ROUND(quantile_cont(i.price,0.5),1) median_price
FROM orders o JOIN items i USING(order_id) WHERE o.order_status<>'canceled' AND o.order_purchase_timestamp>='2018-03-01' AND o.order_purchase_timestamp<'2018-09-01' GROUP BY 1 ORDER BY 1;

-- top items in May 2018 by price
SELECT i.order_id, i.product_id, i.price, i.freight_value, o.order_purchase_timestamp, o.order_status
FROM orders o JOIN items i USING(order_id) WHERE strftime(o.order_purchase_timestamp,'%Y-%m')='2018-05' ORDER BY i.price DESC LIMIT 15;

-- overall price outliers
SELECT ROUND(quantile_cont(price,0.5),1) p50, ROUND(quantile_cont(price,0.99),1) p99, ROUND(MAX(price),0) max FROM items;

-- ===== explore5 =====
-- duplicate line keys in items
SELECT COUNT(*) dup_keys, SUM(c) extra_rows FROM (SELECT order_id, order_item_id, COUNT(*) c FROM items GROUP BY 1,2 HAVING COUNT(*)>1) t;

-- exact duplicate rows
SELECT COUNT(*) exact_dup_groups, SUM(c-1) extra_rows FROM (SELECT order_id, order_item_id, product_id, seller_id, shipping_limit_date, price, freight_value, COUNT(*) c FROM items GROUP BY ALL HAVING COUNT(*)>1) t;

-- duplicates by month
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') ym, COUNT(*) extra_rows, ROUND(SUM(d.price),0) extra_price
FROM (SELECT *, ROW_NUMBER() OVER (PARTITION BY order_id, order_item_id, product_id, seller_id, shipping_limit_date, price, freight_value ORDER BY 1) rn FROM items) d
JOIN orders o USING(order_id) WHERE d.rn>1 GROUP BY 1 ORDER BY 1;

-- items per order by month
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') ym, ROUND(COUNT(*)*1.0/COUNT(DISTINCT o.order_id),2) items_per_order
FROM orders o JOIN items i USING(order_id) GROUP BY 1 ORDER BY 1;

-- ===== explore6 =====
-- where does the time go: seller handling vs carrier transit, delivered orders
SELECT CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 'late' ELSE 'on time' END st, COUNT(*) n,
 ROUND(AVG(date_diff('hour', order_purchase_timestamp, order_approved_at))/24,2) purchase_to_approve_d,
 ROUND(AVG(date_diff('hour', order_approved_at, order_delivered_carrier_date))/24,2) seller_handling_d,
 ROUND(AVG(date_diff('hour', order_delivered_carrier_date, order_delivered_customer_date))/24,2) carrier_transit_d,
 ROUND(AVG(date_diff('day', order_delivered_customer_date, order_estimated_delivery_date)),2) avg_days_vs_estimate
FROM orders WHERE order_status='delivered' AND order_delivered_customer_date IS NOT NULL AND order_delivered_carrier_date IS NOT NULL AND order_approved_at IS NOT NULL GROUP BY 1;

-- late rate by seller state vs customer state (delivered orders, 2017-2018 complete)
SELECT s.seller_state, COUNT(*) n, ROUND(100.0*AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END),1) pct_late,
 ROUND(AVG(date_diff('day', o.order_delivered_carrier_date, o.order_delivered_customer_date)),1) transit_d
FROM orders o JOIN items i USING(order_id) JOIN sellers s USING(seller_id)
WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL GROUP BY 1 HAVING COUNT(*)>1000 ORDER BY pct_late DESC;

-- region groups
SELECT CASE WHEN c.customer_state='SP' THEN 'SP' WHEN c.customer_state IN ('RJ','MG','ES') THEN 'RJ/MG/ES' WHEN c.customer_state IN ('PR','SC','RS') THEN 'South' WHEN c.customer_state IN ('DF','GO','MT','MS') THEN 'Center-West' ELSE 'North/Northeast' END region,
 COUNT(*) orders, ROUND(100.0*COUNT(*)/SUM(COUNT(*)) OVER (),1) share_pct,
 ROUND(AVG(date_diff('day', o.order_purchase_timestamp, o.order_delivered_customer_date)),1) avg_days,
 ROUND(100.0*AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END),1) pct_late
FROM orders o JOIN customers c USING(customer_id) WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL GROUP BY 1 ORDER BY 3 DESC;

-- payments on duplicated May-2018 orders
SELECT COUNT(*) orders_with_dup_items, SUM(CASE WHEN p.n>1 THEN 1 ELSE 0 END) orders_multi_payment FROM
 (SELECT order_id FROM items GROUP BY 1,order_item_id,product_id,seller_id,shipping_limit_date,price,freight_value HAVING COUNT(*)>1) d
 LEFT JOIN (SELECT order_id, COUNT(*) n FROM payments GROUP BY 1) p USING(order_id);

-- ===== explore7 =====
SELECT COUNT(*) rows_dedup, ROUND(SUM(price),0) price, ROUND(SUM(freight_value),0) freight FROM items_dd;

-- growth Jan-Aug, deduped, excluding canceled and unavailable
SELECT strftime(o.order_purchase_timestamp,'%Y') yr, COUNT(DISTINCT o.order_id) orders, ROUND(SUM(i.price+i.freight_value),0) gmv
FROM orders o JOIN items_dd i USING(order_id)
WHERE o.order_status NOT IN ('canceled','unavailable') AND strftime(o.order_purchase_timestamp,'%m') BETWEEN '01' AND '08' AND strftime(o.order_purchase_timestamp,'%Y') IN ('2017','2018')
GROUP BY 1 ORDER BY 1;

-- monthly deduped gmv 2018
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') ym, ROUND(SUM(i.price+i.freight_value),0) gmv, COUNT(DISTINCT o.order_id) orders
FROM orders o JOIN items_dd i USING(order_id) WHERE o.order_status NOT IN ('canceled','unavailable') GROUP BY 1 ORDER BY 1;

-- repeat customers
SELECT COUNT(DISTINCT customer_unique_id) unique_customers FROM customers;
SELECT COUNT(*) FILTER (WHERE n=1) one_order, ROUND(100.0*COUNT(*) FILTER (WHERE n=1)/COUNT(*),2) pct_one_order FROM (SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) n FROM orders o JOIN customers c USING(customer_id) GROUP BY 1);

-- late stats
SELECT COUNT(*) delivered_n, SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 END) late_n,
 ROUND(100.0*AVG(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END),2) pct_late,
 ROUND(quantile_cont(date_diff('day', order_estimated_delivery_date, order_delivered_customer_date),0.5),1) median_days_late_when_late
FROM orders WHERE order_status='delivered' AND order_delivered_customer_date IS NOT NULL;
SELECT ROUND(quantile_cont(date_diff('day', order_estimated_delivery_date, order_delivered_customer_date),0.5),1) med FROM orders WHERE order_status='delivered' AND order_delivered_customer_date > order_estimated_delivery_date;

-- ===== explore8 =====
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') ym, COUNT(*) items, ROUND(SUM(i.price),0) price, ROUND(SUM(i.freight_value),0) freight, ROUND(MAX(i.freight_value),0) max_freight, ROUND(MAX(i.price),0) max_price
FROM orders o JOIN items i USING(order_id) WHERE o.order_status NOT IN ('canceled','unavailable') AND o.order_purchase_timestamp>='2018-01-01' AND o.order_purchase_timestamp<'2018-09-01' GROUP BY 1 ORDER BY 1;
SELECT o.order_id, o.order_purchase_timestamp, i.order_item_id, i.product_id, i.price, i.freight_value FROM orders o JOIN items i USING(order_id) WHERE strftime(o.order_purchase_timestamp,'%Y-%m')='2018-06' ORDER BY i.freight_value DESC LIMIT 5;

-- ===== explore9 =====
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') ym, COUNT(*) items,
 SUM(CASE WHEN i.freight_value > 500 THEN 1 ELSE 0 END) freight_gt500,
 SUM(CASE WHEN i.freight_value > i.price THEN 1 ELSE 0 END) freight_gt_price,
 ROUND(quantile_cont(i.freight_value,0.5),1) med_freight, ROUND(quantile_cont(i.price,0.5),1) med_price
FROM items_dd i JOIN orders o USING(order_id) GROUP BY 1 ORDER BY 1;

-- ===== explore10 =====
SELECT COUNT(*) rows_freight_gt_price, ROUND(SUM(freight_value),0) freight_sum FROM items WHERE freight_value > price;
SELECT ROUND(quantile_cont(freight_value,0.99),1) p99_freight, ROUND(quantile_cont(freight_value,0.999),1) p999 FROM items;
SELECT COUNT(*) n_gt_1000, ROUND(SUM(freight_value),0) s FROM items WHERE freight_value>1000;
SELECT ROUND(MAX(freight_value),0) max_f FROM items;

-- ===== Data checks and reconciliation =====
-- Check 1: duplicate item rows (exact copies of order_id, order_item_id, product, seller, shipping date, price, freight)
SELECT COUNT(*) AS raw_item_rows, (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM items)) AS distinct_item_rows,
       COUNT(*) - (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM items)) AS exact_duplicate_rows
FROM items;

-- Check 2: where the duplicate rows fall, by purchase month
SELECT strftime(o.order_purchase_timestamp, '%Y-%m') AS ym,
       COUNT(*) AS raw_rows,
       (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM items) d JOIN orders oo USING (order_id) WHERE strftime(oo.order_purchase_timestamp,'%Y-%m') = strftime(o.order_purchase_timestamp, '%Y-%m')) AS distinct_rows,
       ROUND(SUM(i.price), 0) AS raw_price_rs
FROM items i JOIN orders o USING (order_id)
WHERE strftime(o.order_purchase_timestamp, '%Y-%m') IN ('2018-04','2018-05','2018-06')
GROUP BY 1 ORDER BY 1;

-- Check 3: freight outliers by month (distinct item rows)
SELECT strftime(o.order_purchase_timestamp, '%Y-%m') AS ym,
       COUNT(*) AS items,
       SUM(CASE WHEN d.freight_value > 500 THEN 1 ELSE 0 END) AS freight_over_500,
       ROUND(SUM(CASE WHEN d.freight_value > 500 THEN d.freight_value ELSE 0 END), 0) AS freight_over_500_rs,
       ROUND(MAX(d.freight_value), 0) AS max_freight_rs
FROM (SELECT DISTINCT * FROM items) d JOIN orders o USING (order_id)
WHERE o.order_purchase_timestamp >= '2017-01-01'
GROUP BY 1 ORDER BY 1;

-- Check 4: transit timing, delivered orders, late vs on time (medians in days)
SELECT CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 'late' ELSE 'on time' END AS st,
       COUNT(*) AS orders,
       ROUND(quantile_cont(date_diff('hour', order_approved_at, order_delivered_carrier_date) / 24.0, 0.5), 1) AS median_seller_handling_days,
       ROUND(quantile_cont(date_diff('hour', order_delivered_carrier_date, order_delivered_customer_date) / 24.0, 0.5), 1) AS median_carrier_to_customer_days
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
  AND order_delivered_carrier_date IS NOT NULL AND order_approved_at IS NOT NULL
GROUP BY 1 ORDER BY 1;

-- Check 5: lateness by seller state (is it the seller or the customer's location?)
SELECT s.seller_state, COUNT(DISTINCT o.order_id) AS orders,
       ROUND(100.0 * AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END), 1) AS pct_late
FROM orders o JOIN (SELECT DISTINCT order_id, seller_id FROM items) i USING (order_id) JOIN sellers s USING (seller_id)
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1 HAVING COUNT(DISTINCT o.order_id) > 1000 ORDER BY pct_late DESC;

-- Check 6: order status and reconciliation of order and item totals by year
SELECT strftime(order_purchase_timestamp, '%Y') AS yr, COUNT(*) AS orders,
       COUNT(*) FILTER (WHERE order_status = 'delivered') AS delivered,
       COUNT(*) FILTER (WHERE order_status IN ('canceled','unavailable')) AS canceled_or_unavailable
FROM orders GROUP BY 1 ORDER BY 1;

SELECT (SELECT COUNT(*) FROM orders) AS orders_rows,
       (SELECT COUNT(DISTINCT order_id) FROM items) AS orders_with_items,
       (SELECT COUNT(*) FROM items) AS item_rows,
       (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM items)) AS distinct_item_rows,
       (SELECT COUNT(*) FROM customers) AS customer_rows,
       (SELECT COUNT(DISTINCT customer_unique_id) FROM customers) AS unique_customers;

-- Check 7: missing months in the purchase timeline
SELECT ym FROM (SELECT strftime(order_purchase_timestamp, '%Y-%m') AS ym, COUNT(*) n FROM orders GROUP BY 1) WHERE ym BETWEEN '2016-09' AND '2018-10' ORDER BY ym;
-- Check: orders with no delivery date, and status of the 8 delivered orders without a date
SELECT COUNT(*) AS no_delivery_date, COUNT(*) FILTER (WHERE order_status='delivered') AS status_delivered_no_date
FROM orders WHERE order_delivered_customer_date IS NULL;
