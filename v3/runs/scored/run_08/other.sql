-- Other checks run while exploring (not findings themselves)

-- Q1: order status and date range
SELECT order_status, count(*) n, min(order_purchase_timestamp) first_ts, max(order_purchase_timestamp) last_ts
FROM orders GROUP BY 1 ORDER BY 2 DESC;

-- Q2: full-row duplicates per table
SELECT 'items' t, count(*) - (SELECT count(*) FROM (SELECT DISTINCT * FROM items)) AS full_dup_rows FROM items
UNION ALL SELECT 'reviews', count(*) - (SELECT count(*) FROM (SELECT DISTINCT * FROM reviews)) FROM reviews
UNION ALL SELECT 'payments', count(*) - (SELECT count(*) FROM (SELECT DISTINCT * FROM payments)) FROM payments
UNION ALL SELECT 'orders', count(*) - (SELECT count(*) FROM (SELECT DISTINCT * FROM orders)) FROM orders;

-- Q3: key checks
SELECT 'items (order_id, order_item_id) repeats' k, count(*) - count(DISTINCT (order_id, order_item_id)) d FROM items
UNION ALL SELECT 'reviews review_id repeats across orders', count(*) - count(DISTINCT review_id) FROM reviews
UNION ALL SELECT 'orders order_id repeats', count(*) - count(DISTINCT order_id) FROM orders
UNION ALL SELECT 'customers customer_id repeats', count(*) - count(DISTINCT customer_id) FROM customers
UNION ALL SELECT 'products product_id repeats', count(*) - count(DISTINCT product_id) FROM products
UNION ALL SELECT 'sellers seller_id repeats', count(*) - count(DISTINCT seller_id) FROM sellers;

-- Q4: orphan checks
SELECT 'orders without items' k, count(*) n FROM orders WHERE order_id NOT IN (SELECT order_id FROM items)
UNION ALL SELECT 'items without order', count(*) FROM items WHERE order_id NOT IN (SELECT order_id FROM orders)
UNION ALL SELECT 'orders without customer', count(*) FROM orders o LEFT JOIN customers c USING (customer_id) WHERE c.customer_id IS NULL
UNION ALL SELECT 'delivered orders with no delivered date', count(*) FROM orders WHERE order_status='delivered' AND order_delivered_customer_date IS NULL;

-- Q5: monthly order counts over the full range (partial months at both ends)
SELECT strftime(order_purchase_timestamp,'%Y-%m') m, count(*) orders FROM orders GROUP BY 1 ORDER BY 1;

-- Q6: payments by order status
SELECT order_status, count(*) n, round(sum(payment_value),0) pay FROM orders JOIN payments USING (order_id) GROUP BY 1 ORDER BY 2 DESC;

-- Q7: monthly freight per item (sanity check that surfaced the Jun-Aug 2018 freight issue)
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') m, count(*) items,
       round(avg(i.price),2) avg_price, round(avg(i.freight_value),2) avg_freight,
       round(median(i.freight_value),2) med_freight, round(max(i.freight_value),0) max_freight
FROM orders o JOIN (SELECT DISTINCT * FROM items) i USING (order_id)
WHERE o.order_status NOT IN ('canceled','unavailable')
GROUP BY 1 ORDER BY 1;

-- Q8: reviews per order (orders with more than one review)
SELECT n_reviews, count(*) orders FROM (SELECT order_id, count(*) n_reviews FROM reviews GROUP BY 1) GROUP BY 1 ORDER BY 1;

-- Q9: review scores overall
SELECT review_score, count(*) n FROM reviews GROUP BY 1 ORDER BY 1;

-- Q10: order-level late rate by seller state (delivered orders, first-look)
WITH it AS (SELECT DISTINCT order_id, seller_id FROM items)
SELECT s.seller_state, count(DISTINCT o.order_id) orders,
       round(100.0*avg(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END),1) late_pct
FROM orders o JOIN it USING (order_id) JOIN sellers s USING (seller_id)
WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1 HAVING count(DISTINCT o.order_id) > 1000 ORDER BY late_pct DESC;

-- Q11: RJ customers' late rate by month (first look at the RJ pattern)
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') m, count(*) n,
       round(100.0*avg(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END),1) late_pct
FROM orders o JOIN customers c USING (customer_id)
WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL AND c.customer_state='RJ'
GROUP BY 1 ORDER BY 1;

-- Q12: payment check on the freight anomaly orders (also in finding5.sql)
-- Q13: daily review counts around June 2018 (also in finding4.sql)
-- Q14: positive-wording check on 1-star reviews by window (also in finding4.sql)
