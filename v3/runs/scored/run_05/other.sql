-- Q1: order status counts and date range
SELECT order_status, COUNT(*) AS n, MIN(order_purchase_timestamp) AS first_purchase, MAX(order_purchase_timestamp) AS last_purchase
FROM orders GROUP BY order_status ORDER BY n DESC;
-- Q2: row counts and key uniqueness
SELECT (SELECT COUNT(*) FROM orders) AS orders_n,
       (SELECT COUNT(DISTINCT order_id) FROM orders) AS orders_distinct,
       (SELECT COUNT(*) FROM customers) AS customers_n,
       (SELECT COUNT(DISTINCT customer_unique_id) FROM customers) AS unique_customers,
       (SELECT COUNT(*) FROM items) AS items_n,
       (SELECT COUNT(*) FROM reviews) AS reviews_n,
       (SELECT COUNT(DISTINCT order_id) FROM reviews) AS reviewed_orders,
       (SELECT COUNT(*) FROM payments) AS payments_n,
       (SELECT COUNT(*) FROM products) AS products_n,
       (SELECT COUNT(*) FROM sellers) AS sellers_n,
       (SELECT COUNT(*) FROM categories) AS categories_n;

-- ==== explore1 (exploration)
-- Late delivery vs review score (delivered orders with both dates)
WITH d AS (
  SELECT o.order_id,
         o.order_delivered_customer_date > o.order_estimated_delivery_date AS late,
         date_diff('day', o.order_estimated_delivery_date, o.order_delivered_customer_date) AS days_vs_est
  FROM orders o
  WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL
)
SELECT d.late, COUNT(*) AS orders, ROUND(AVG(r.review_score),3) AS avg_score,
       ROUND(100.0*AVG(CASE WHEN r.review_score<=2 THEN 1 ELSE 0 END),2) AS pct_1_2,
       ROUND(AVG(d.days_vs_est),1) AS avg_days_vs_est
FROM d JOIN reviews r USING(order_id)
GROUP BY d.late ORDER BY d.late;
-- Overall review score distribution
SELECT review_score, COUNT(*) AS n, ROUND(100.0*COUNT(*)/SUM(COUNT(*)) OVER (),2) AS pct FROM reviews GROUP BY review_score ORDER BY review_score;
-- Late rate by month
SELECT strftime(order_purchase_timestamp,'%Y-%m') AS ym, COUNT(*) AS delivered,
       ROUND(100.0*AVG(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END),2) AS late_pct
FROM orders WHERE order_status='delivered' AND order_delivered_customer_date IS NOT NULL
GROUP BY ym ORDER BY ym;

-- ==== explore2 (exploration)
-- Monthly GMV (item price + freight) for non-canceled/unavailable orders
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') AS ym, COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(i.price),0) AS item_revenue, ROUND(SUM(i.freight_value),0) AS freight
FROM orders o JOIN items i USING(order_id)
WHERE o.order_status NOT IN ('canceled','unavailable')
GROUP BY ym ORDER BY ym;
-- Overall totals
SELECT ROUND(SUM(price),2) AS item_rev, ROUND(SUM(freight_value),2) AS freight, ROUND(SUM(price+freight_value),2) AS total,
       ROUND(100*SUM(freight_value)/SUM(price),2) AS freight_pct_of_price
FROM items i JOIN orders o USING(order_id) WHERE o.order_status NOT IN ('canceled','unavailable');
-- Category concentration
SELECT COALESCE(c.product_category_name_english, p.product_category_name,'(none)') AS category,
       COUNT(*) AS items, ROUND(SUM(i.price),0) AS revenue,
       ROUND(100*SUM(i.price)/SUM(SUM(i.price)) OVER (),2) AS pct_rev
FROM items i JOIN orders o USING(order_id) LEFT JOIN products p USING(product_id)
LEFT JOIN categories c ON c.product_category_name=p.product_category_name
WHERE o.order_status NOT IN ('canceled','unavailable')
GROUP BY category ORDER BY revenue DESC LIMIT 15;

-- ==== explore3 (exploration)
-- Top item rows by price and by freight
SELECT i.order_id, i.order_item_id, i.product_id, i.seller_id, i.price, i.freight_value, o.order_purchase_timestamp, o.order_status
FROM items i JOIN orders o USING(order_id) ORDER BY i.price DESC LIMIT 10;
SELECT i.order_id, i.order_item_id, i.price, i.freight_value, o.order_purchase_timestamp, o.order_status, p.product_category_name, s.seller_state
FROM items i JOIN orders o USING(order_id) LEFT JOIN products p USING(product_id) LEFT JOIN sellers s USING(seller_id)
ORDER BY i.freight_value DESC LIMIT 10;
-- Monthly freight-to-price ratio and avg freight per item
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') AS ym, COUNT(*) AS items,
       ROUND(AVG(i.price),2) AS avg_price, ROUND(AVG(i.freight_value),2) AS avg_freight,
       ROUND(100*SUM(i.freight_value)/SUM(i.price),1) AS freight_pct
FROM items i JOIN orders o USING(order_id) WHERE o.order_status NOT IN ('canceled','unavailable')
GROUP BY ym ORDER BY ym;
-- Price and freight distribution
SELECT quantile_cont(price,[0.5,0.9,0.99,0.999]) AS price_q, quantile_cont(freight_value,[0.5,0.9,0.99,0.999]) AS freight_q, MAX(price) AS max_price, MAX(freight_value) AS max_freight FROM items;

-- ==== explore4 (exploration)
-- Freight anomaly: freight by seller state and month, 2018-05 to 2018-08
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') AS ym, s.seller_state, COUNT(*) AS items,
       ROUND(AVG(i.freight_value),2) AS avg_freight, ROUND(AVG(i.price),2) AS avg_price,
       SUM(CASE WHEN i.freight_value > i.price THEN 1 ELSE 0 END) AS freight_gt_price
FROM items i JOIN orders o USING(order_id) JOIN sellers s USING(seller_id)
WHERE o.order_purchase_timestamp >= '2018-04-01' AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY ym, s.seller_state ORDER BY items DESC LIMIT 30;
-- Count of items where freight exceeds price, by month
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') AS ym, COUNT(*) AS items,
       SUM(CASE WHEN i.freight_value > i.price THEN 1 ELSE 0 END) AS freight_gt_price,
       ROUND(AVG(i.freight_value),2) AS avg_freight
FROM items i JOIN orders o USING(order_id)
GROUP BY ym ORDER BY ym;
-- 2018-05 spike: items per order and per seller
SELECT i.seller_id, COUNT(*) AS items, COUNT(DISTINCT i.order_id) AS orders, ROUND(SUM(i.price),0) AS rev
FROM items i JOIN orders o USING(order_id)
WHERE strftime(o.order_purchase_timestamp,'%Y-%m')='2018-05'
GROUP BY i.seller_id ORDER BY items DESC LIMIT 8;

-- ==== explore5 (exploration)
-- SC sellers with very high freight: which sellers, how many items
SELECT i.seller_id, s.seller_city, COUNT(*) AS items, ROUND(AVG(i.freight_value),0) AS avg_freight,
       ROUND(AVG(i.price),0) AS avg_price, MIN(o.order_purchase_timestamp) AS first_dt, MAX(o.order_purchase_timestamp) AS last_dt
FROM items i JOIN orders o USING(order_id) JOIN sellers s USING(seller_id)
WHERE i.freight_value > 1000
GROUP BY i.seller_id, s.seller_city ORDER BY items DESC LIMIT 10;
-- Total rows with freight > 1000 and how many are from one seller
SELECT COUNT(*) AS rows_freight_gt_1000, COUNT(DISTINCT seller_id) AS sellers, ROUND(SUM(freight_value),0) AS freight_sum FROM items WHERE freight_value>1000;
-- Freight relative to price in the anomaly sellers vs others, June-Aug 2018
SELECT CASE WHEN i.freight_value>1000 THEN 'anomalous' ELSE 'normal' END AS grp, COUNT(*) items,
       ROUND(SUM(i.freight_value),0) freight, ROUND(SUM(i.price),0) price
FROM items i JOIN orders o USING(order_id)
WHERE o.order_purchase_timestamp >= '2018-06-01' AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY grp;
-- Same order: is freight repeated across items? sample of anomalous orders
SELECT i.order_id, COUNT(*) n_items, ROUND(SUM(i.freight_value),0) order_freight, ROUND(SUM(i.price),0) order_price, MAX(i.freight_value) max_item_freight
FROM items i WHERE i.order_id IN (SELECT order_id FROM items WHERE freight_value>1000) GROUP BY i.order_id ORDER BY n_items DESC LIMIT 5;

-- ==== explore6 (exploration)
-- Repeat purchase: customers by number of delivered/valid orders
WITH oc AS (
  SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS n
  FROM orders o JOIN customers c USING(customer_id) WHERE o.order_status NOT IN ('canceled','unavailable')
  GROUP BY 1)
SELECT CASE WHEN n=1 THEN '1 order' WHEN n=2 THEN '2 orders' ELSE '3+ orders' END AS bucket, COUNT(*) customers,
       ROUND(100.0*COUNT(*)/SUM(COUNT(*)) OVER (),2) pct FROM oc GROUP BY bucket ORDER BY 1;
-- Payments: type mix
SELECT payment_type, COUNT(DISTINCT order_id) orders, ROUND(SUM(payment_value),0) value,
       ROUND(100*SUM(payment_value)/SUM(SUM(payment_value)) OVER (),2) pct_value,
       ROUND(AVG(payment_installments),2) avg_inst,
       ROUND(100.0*AVG(CASE WHEN payment_installments>1 THEN 1 ELSE 0 END),1) pct_multi_inst
FROM payments GROUP BY payment_type ORDER BY value DESC;
-- Installments: avg order value by installment bucket (credit_card only)
SELECT CASE WHEN payment_installments=1 THEN '1' WHEN payment_installments<=3 THEN '2-3' WHEN payment_installments<=6 THEN '4-6' WHEN payment_installments<=10 THEN '7-10' ELSE '11+' END AS inst_bucket,
       COUNT(*) n, ROUND(AVG(payment_value),2) avg_val FROM payments WHERE payment_type='credit_card' GROUP BY 1 ORDER BY 1;
-- Customer state: orders, share, avg delivery days, late %, avg review, freight pct
SELECT c.customer_state AS state, COUNT(DISTINCT o.order_id) orders,
       ROUND(100.0*COUNT(DISTINCT o.order_id)/SUM(COUNT(DISTINCT o.order_id)) OVER (),2) pct_orders,
       ROUND(AVG(date_diff('day',o.order_purchase_timestamp,o.order_delivered_customer_date)),1) avg_days_to_deliver,
       ROUND(100.0*AVG(CASE WHEN o.order_delivered_customer_date>o.order_estimated_delivery_date THEN 1 ELSE 0 END),1) late_pct,
       ROUND(AVG(r.review_score),2) avg_review
FROM orders o JOIN customers c USING(customer_id) LEFT JOIN reviews r USING(order_id)
WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY state ORDER BY orders DESC;

-- ==== explore7 (exploration)
-- Late rate by seller state -> customer state (delivered orders), top lanes by volume
SELECT s.seller_state, c.customer_state, COUNT(*) orders,
       ROUND(100.0*AVG(CASE WHEN o.order_delivered_customer_date>o.order_estimated_delivery_date THEN 1 ELSE 0 END),1) late_pct,
       ROUND(AVG(date_diff('day',o.order_purchase_timestamp,o.order_delivered_customer_date)),1) avg_days
FROM orders o JOIN customers c USING(customer_id) JOIN items i USING(order_id) JOIN sellers s USING(seller_id)
WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1,2 HAVING COUNT(*)>=1000 ORDER BY orders DESC LIMIT 15;
-- RJ late rate by month
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') ym, COUNT(*) orders,
       ROUND(100.0*AVG(CASE WHEN o.order_delivered_customer_date>o.order_estimated_delivery_date THEN 1 ELSE 0 END),1) late_pct
FROM orders o JOIN customers c USING(customer_id)
WHERE c.customer_state='RJ' AND o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY ym ORDER BY ym;
-- Overall late share of delivered orders
SELECT COUNT(*) delivered_with_date, SUM(CASE WHEN order_delivered_customer_date>order_estimated_delivery_date THEN 1 ELSE 0 END) late,
       ROUND(100.0*AVG(CASE WHEN order_delivered_customer_date>order_estimated_delivery_date THEN 1 ELSE 0 END),2) late_pct
FROM orders WHERE order_status='delivered' AND order_delivered_customer_date IS NOT NULL;

-- ==== explore8 (exploration)
-- Items per order by month
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') ym, COUNT(DISTINCT o.order_id) orders, COUNT(*) items,
       ROUND(1.0*COUNT(*)/COUNT(DISTINCT o.order_id),3) items_per_order
FROM items i JOIN orders o USING(order_id) GROUP BY ym ORDER BY ym;
-- Duplicate-looking item rows (same order, product, seller, price) in May 2018 vs other months
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') ym, COUNT(*) dup_groups
FROM (SELECT order_id, product_id, seller_id, price, COUNT(*) c FROM items GROUP BY 1,2,3,4 HAVING COUNT(*)>1) d
JOIN orders o USING(order_id) GROUP BY ym ORDER BY ym;
-- May 2018: which states/sellers carry the extra items
SELECT s.seller_state, COUNT(*) items FROM items i JOIN orders o USING(order_id) JOIN sellers s USING(seller_id)
WHERE strftime(o.order_purchase_timestamp,'%Y-%m') IN ('2018-04','2018-05') GROUP BY 1,
  s.seller_state ORDER BY items DESC LIMIT 5;

-- ==== explore9 (exploration)
-- Inspect duplicate-looking groups: are order_item_id and shipping_limit_date distinct?
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') ym, COUNT(*) groups, SUM(d.c) rows_in_groups,
       SUM(CASE WHEN d.distinct_oi = d.c THEN 1 ELSE 0 END) groups_all_distinct_item_ids,
       SUM(CASE WHEN d.distinct_ts < d.c THEN 1 ELSE 0 END) groups_with_repeat_ship_ts
FROM (SELECT order_id, product_id, seller_id, price, COUNT(*) c, COUNT(DISTINCT order_item_id) distinct_oi, COUNT(DISTINCT shipping_limit_date) distinct_ts
      FROM items GROUP BY 1,2,3,4 HAVING COUNT(*)>1) d
JOIN orders o USING(order_id) GROUP BY ym ORDER BY ym;
-- Sample May 2018 duplicate group
SELECT i.* FROM items i WHERE (order_id, product_id, seller_id, price) IN (
  SELECT order_id, product_id, seller_id, price FROM items GROUP BY 1,2,3,4 HAVING COUNT(*)>1 LIMIT 1);

