-- Exploratory SQL run while building the brief

-- from other
-- Overview: row counts and status mix
SELECT 'orders' t, COUNT(*) n FROM orders UNION ALL
SELECT 'items', COUNT(*) FROM items UNION ALL
SELECT 'payments', COUNT(*) FROM payments UNION ALL
SELECT 'reviews', COUNT(*) FROM reviews UNION ALL
SELECT 'customers', COUNT(*) FROM customers UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers UNION ALL
SELECT 'products', COUNT(*) FROM products;
SELECT order_status, COUNT(*) n FROM orders GROUP BY 1 ORDER BY 2 DESC;
SELECT MIN(order_purchase_timestamp), MAX(order_purchase_timestamp) FROM orders;
SELECT COUNT(DISTINCT customer_unique_id) unique_customers, COUNT(*) customers FROM customers;

-- from explore1
-- Monthly orders and GMV (delivered+shipped etc, all non-canceled)
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') ym, COUNT(DISTINCT o.order_id) orders,
  ROUND(SUM(i.price),0) item_gmv, ROUND(SUM(i.price+i.freight_value),0) gross
FROM orders o JOIN items i USING(order_id)
GROUP BY 1 ORDER BY 1;

-- from explore2
-- Review score by delivery timing
WITH d AS (
 SELECT o.order_id, o.order_delivered_customer_date d, o.order_estimated_delivery_date e, r.review_score s
 FROM orders o JOIN reviews r USING(order_id)
 WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL)
SELECT CASE WHEN d<=e THEN 'on time' ELSE 'late' END timing, COUNT(*) n,
 ROUND(AVG(s),2) avg_score, ROUND(AVG(CASE WHEN s<=2 THEN 1.0 ELSE 0 END)*100,1) pct_1_2
FROM d GROUP BY 1;
-- Late share overall and by days late bucket
WITH d AS (
 SELECT o.order_id, date_diff('day', o.order_estimated_delivery_date, o.order_delivered_customer_date) late_days, r.review_score s
 FROM orders o JOIN reviews r USING(order_id)
 WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL)
SELECT CASE WHEN late_days<=0 THEN '0 on time/early' WHEN late_days<=3 THEN '1 1-3 days' WHEN late_days<=7 THEN '2 4-7 days' WHEN late_days<=14 THEN '3 8-14 days' ELSE '4 15+ days' END bucket,
 COUNT(*) n, ROUND(AVG(s),2) avg_score, ROUND(AVG(CASE WHEN s<=2 THEN 1.0 ELSE 0 END)*100,1) pct_1_2
FROM d GROUP BY 1 ORDER BY 1;
-- Overall delivered orders late share
SELECT COUNT(*) delivered, SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) late
FROM orders WHERE order_status='delivered' AND order_delivered_customer_date IS NOT NULL;

-- from explore3
-- Payments
SELECT payment_type, COUNT(*) n, ROUND(SUM(payment_value),0) value, ROUND(AVG(payment_installments),2) avg_inst,
 ROUND(AVG(CASE WHEN payment_installments>1 THEN 1.0 ELSE 0 END)*100,1) pct_installments
FROM payments GROUP BY 1 ORDER BY 3 DESC;
-- Category revenue
SELECT COALESCE(c.product_category_name_english,p.product_category_name,'(none)') cat, COUNT(*) items, ROUND(SUM(i.price),0) rev,
 ROUND(AVG(i.price),2) avg_price
FROM items i JOIN products p USING(product_id) LEFT JOIN categories c ON c.product_category_name=p.product_category_name
GROUP BY 1 ORDER BY 3 DESC LIMIT 15;
-- Customer states
SELECT c.customer_state, COUNT(DISTINCT o.order_id) orders, ROUND(SUM(i.price),0) rev
FROM orders o JOIN customers c USING(customer_id) JOIN items i USING(order_id)
GROUP BY 1 ORDER BY 3 DESC LIMIT 10;

-- from explore4
-- May 2018 spike: top items by price in 2018-05
SELECT i.order_id, i.price, i.freight_value, p.product_category_name, o.order_purchase_timestamp, o.order_status
FROM items i JOIN orders o USING(order_id) JOIN products p USING(product_id)
WHERE strftime(o.order_purchase_timestamp,'%Y-%m')='2018-05' ORDER BY i.price DESC LIMIT 8;
-- Distribution of price in 2018-05 vs 2018-04
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') ym, COUNT(*) n, ROUND(AVG(i.price),1) avg_p, ROUND(MEDIAN(i.price),1) med_p, ROUND(MAX(i.price),0) max_p,
 ROUND(SUM(CASE WHEN i.price>5000 THEN i.price ELSE 0 END),0) big_item_rev
FROM items i JOIN orders o USING(order_id) WHERE o.order_purchase_timestamp>='2018-03-01' AND o.order_purchase_timestamp<'2018-09-01' GROUP BY 1 ORDER BY 1;
-- Late-days 15+ bucket by status
WITH d AS (SELECT o.order_status, date_diff('day', o.order_estimated_delivery_date, o.order_delivered_customer_date) late_days, r.review_score s
 FROM orders o JOIN reviews r USING(order_id) WHERE o.order_delivered_customer_date IS NOT NULL)
SELECT order_status, COUNT(*) n, ROUND(AVG(late_days),1) avg_late, ROUND(AVG(s),2) avg_score FROM d WHERE late_days>=15 GROUP BY 1;
-- Repeat purchase
SELECT orders_per_customer, COUNT(*) customers FROM (
 SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) orders_per_customer FROM customers c JOIN orders o USING(customer_id) GROUP BY 1)
GROUP BY 1 ORDER BY 1;
-- Seller concentration: share of GMV from top 10% sellers
WITH s AS (SELECT seller_id, SUM(price) gmv FROM items GROUP BY 1), r AS (SELECT seller_id, gmv, ROW_NUMBER() OVER (ORDER BY gmv DESC) rn, COUNT(*) OVER () n FROM s)
SELECT ROUND(SUM(CASE WHEN rn<=n*0.1 THEN gmv END)/SUM(gmv)*100,1) top10pct_share, COUNT(*) sellers FROM r;
-- Freight share by state
SELECT c.customer_state, ROUND(SUM(i.freight_value)/SUM(i.price)*100,1) freight_pct_of_price, COUNT(*) items
FROM items i JOIN orders o USING(order_id) JOIN customers c USING(customer_id)
GROUP BY 1 ORDER BY 2 DESC LIMIT 27;

-- from explore5
-- Items per order by month (2018 focus)
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') ym, COUNT(DISTINCT o.order_id) orders, COUNT(*) items, ROUND(COUNT(*)*1.0/COUNT(DISTINCT o.order_id),2) items_per_order
FROM orders o JOIN items i USING(order_id) WHERE o.order_purchase_timestamp>='2017-10-01' AND o.order_purchase_timestamp<'2018-09-01' GROUP BY 1 ORDER BY 1;
-- Which sellers drive May 2018 item volume
SELECT i.seller_id, COUNT(*) items, ROUND(SUM(i.price),0) rev FROM items i JOIN orders o USING(order_id)
WHERE strftime(o.order_purchase_timestamp,'%Y-%m')='2018-05' GROUP BY 1 ORDER BY 2 DESC LIMIT 5;
-- Orders in May 2018 with more than 5 items
SELECT COUNT(*) orders_gt5 FROM (SELECT order_id, COUNT(*) n FROM items i JOIN orders o USING(order_id) WHERE strftime(o.order_purchase_timestamp,'%Y-%m')='2018-05' GROUP BY 1 HAVING COUNT(*)>5);
-- Late rate by customer state
SELECT c.customer_state, COUNT(*) delivered, ROUND(AVG(CASE WHEN o.order_delivered_customer_date>o.order_estimated_delivery_date THEN 1.0 ELSE 0 END)*100,1) late_pct,
 ROUND(AVG(r.review_score),2) avg_score
FROM orders o JOIN customers c USING(customer_id) LEFT JOIN reviews r USING(order_id)
WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL GROUP BY 1 ORDER BY late_pct DESC LIMIT 27;
-- Overall score by review
SELECT ROUND(AVG(review_score),2) avg_all, COUNT(*) n FROM reviews;
-- Share of revenue by SP seller state
SELECT s.seller_state, ROUND(SUM(i.price),0) rev, ROUND(SUM(i.price)*100.0/(SELECT SUM(price) FROM items),1) pct
FROM items i JOIN sellers s USING(seller_id) GROUP BY 1 ORDER BY 2 DESC LIMIT 5;
-- Late rate by seller state
SELECT s.seller_state, COUNT(DISTINCT o.order_id) n, ROUND(AVG(CASE WHEN o.order_delivered_customer_date>o.order_estimated_delivery_date THEN 1.0 ELSE 0 END)*100,1) late_pct
FROM orders o JOIN items i USING(order_id) JOIN sellers s USING(seller_id) WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL GROUP BY 1 ORDER BY 3 DESC LIMIT 8;

-- from explore6
-- RJ customers: late rate by seller state
SELECT s.seller_state, COUNT(*) n, ROUND(AVG(CASE WHEN o.order_delivered_customer_date>o.order_estimated_delivery_date THEN 1.0 ELSE 0 END)*100,1) late_pct
FROM orders o JOIN customers c USING(customer_id) JOIN items i USING(order_id) JOIN sellers s USING(seller_id)
WHERE c.customer_state='RJ' AND o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL GROUP BY 1 ORDER BY 2 DESC LIMIT 6;
-- Late rate by seller: how concentrated is lateness
WITH s AS (SELECT i.seller_id, COUNT(DISTINCT o.order_id) n, AVG(CASE WHEN o.order_delivered_customer_date>o.order_estimated_delivery_date THEN 1.0 ELSE 0 END) late
 FROM orders o JOIN items i USING(order_id) WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL GROUP BY 1)
SELECT COUNT(*) sellers_with_50plus, SUM(CASE WHEN late>=0.2 THEN 1 ELSE 0 END) sellers_late_20pct_plus FROM s WHERE n>=50;
-- Payment mix by value
SELECT payment_type, ROUND(SUM(payment_value)*100.0/(SELECT SUM(payment_value) FROM payments),1) value_pct FROM payments GROUP BY 1 ORDER BY 2 DESC;
-- Card installment share by value
SELECT ROUND(SUM(CASE WHEN payment_installments>1 THEN payment_value ELSE 0 END)*100.0/SUM(payment_value),1) installment_value_pct,
 ROUND(SUM(CASE WHEN payment_type='credit_card' AND payment_installments>1 THEN payment_value END)*100.0/SUM(CASE WHEN payment_type='credit_card' THEN payment_value END),1) cc_installment_value_pct
FROM payments;
-- Freight share remote vs SP
SELECT CASE WHEN c.customer_state IN ('SP') THEN 'SP' WHEN c.customer_state IN ('AC','AM','AP','PA','RO','RR','TO','MA','PI','CE','RN','PB','PE','AL','SE','BA') THEN 'North/Northeast' ELSE 'Other' END region,
 ROUND(SUM(i.freight_value)/SUM(i.price)*100,1) freight_pct, ROUND(AVG(i.freight_value),2) avg_freight
FROM items i JOIN orders o USING(order_id) JOIN customers c USING(customer_id) GROUP BY 1;
-- Freight vs review score (by order)
WITH f AS (SELECT o.order_id, SUM(i.freight_value)/SUM(i.price) fp FROM items i JOIN orders o USING(order_id) GROUP BY 1)
SELECT CASE WHEN fp<0.2 THEN '<20%' WHEN fp<0.4 THEN '20-40%' WHEN fp<0.6 THEN '40-60%' ELSE '60%+' END bucket, COUNT(*) n, ROUND(AVG(r.review_score),2) avg_score
FROM f JOIN reviews r USING(order_id) GROUP BY 1 ORDER BY 1;

-- from explore7
-- Late rate by lane (seller state -> customer state), lanes with 1000+ delivered orders
SELECT s.seller_state, c.customer_state, COUNT(*) n, ROUND(AVG(CASE WHEN o.order_delivered_customer_date>o.order_estimated_delivery_date THEN 1.0 ELSE 0 END)*100,1) late_pct,
 ROUND(AVG(r.review_score),2) avg_score
FROM orders o JOIN customers c USING(customer_id) JOIN items i USING(order_id) JOIN sellers s USING(seller_id) LEFT JOIN reviews r USING(order_id)
WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL GROUP BY 1,2 HAVING COUNT(*)>=1000 ORDER BY late_pct DESC LIMIT 10;
-- SP sellers: late rate to SP customers vs to RJ customers
SELECT CASE WHEN c.customer_state='RJ' THEN 'SP seller -> RJ customer' WHEN c.customer_state='SP' THEN 'SP seller -> SP customer' ELSE 'SP seller -> other' END lane,
 COUNT(*) n, ROUND(AVG(CASE WHEN o.order_delivered_customer_date>o.order_estimated_delivery_date THEN 1.0 ELSE 0 END)*100,1) late_pct,
 ROUND(AVG(date_diff('day', o.order_purchase_timestamp, o.order_delivered_customer_date)),1) avg_days_to_deliver
FROM orders o JOIN customers c USING(customer_id) JOIN items i USING(order_id) JOIN sellers s USING(seller_id)
WHERE s.seller_state='SP' AND o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL GROUP BY 1 ORDER BY 1;
-- May 2018 bulk orders: revenue in orders with >5 items
WITH x AS (SELECT o.order_id, COUNT(*) n, SUM(i.price) rev FROM orders o JOIN items i USING(order_id) WHERE strftime(o.order_purchase_timestamp,'%Y-%m')='2018-05' GROUP BY 1)
SELECT ROUND(SUM(CASE WHEN n>5 THEN rev END)*100.0/SUM(rev),1) pct_rev_from_bulk, SUM(CASE WHEN n>5 THEN 1 ELSE 0 END) bulk_orders FROM x;
