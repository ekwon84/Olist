-- Exploration: order statuses, date range, totals
SELECT order_status, COUNT(*) AS n FROM orders GROUP BY 1 ORDER BY 2 DESC;
SELECT MIN(order_purchase_timestamp), MAX(order_purchase_timestamp), COUNT(*) FROM orders;
SELECT (SELECT COUNT(*) FROM items) AS items_n, (SELECT ROUND(SUM(price+freight_value),0) FROM items) AS gmv, (SELECT COUNT(DISTINCT seller_id) FROM items) AS sellers_active;

-- Monthly orders and GMV (raw items table)
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') AS ym, COUNT(DISTINCT o.order_id) AS orders, ROUND(SUM(i.price+i.freight_value),0) AS gmv
FROM orders o JOIN items i USING(order_id) GROUP BY 1 ORDER BY 1;

-- Payments mix
SELECT payment_type, COUNT(*) AS n, ROUND(SUM(payment_value),0) AS value FROM payments GROUP BY 1 ORDER BY 3 DESC;

-- Review score distribution
SELECT review_score, COUNT(*) FROM reviews GROUP BY 1 ORDER BY 1;

-- Seller revenue concentration
WITH s AS (SELECT seller_id, SUM(price) AS rev FROM items GROUP BY 1)
SELECT ROUND(100*SUM(CASE WHEN rn<=10 THEN rev END)/SUM(rev),1) AS top10_share,
       ROUND(100*SUM(CASE WHEN rn<=100 THEN rev END)/SUM(rev),1) AS top100_share
FROM (SELECT rev, ROW_NUMBER() OVER (ORDER BY rev DESC) AS rn FROM s);

-- Payment installments on credit card
SELECT CASE WHEN payment_installments=1 THEN '1x' WHEN payment_installments<=3 THEN '2-3x' WHEN payment_installments<=6 THEN '4-6x' WHEN payment_installments<=10 THEN '7-10x' ELSE '11+x' END AS inst,
       COUNT(DISTINCT order_id) AS orders, ROUND(AVG(payment_value),0) AS avg_val
FROM payments WHERE payment_type='credit_card' GROUP BY 1 ORDER BY 1;

-- Duplicate review ids (multi-order reviews) and dataset checks
SELECT COUNT(*) AS rows_n, COUNT(DISTINCT review_id) AS distinct_ids FROM reviews;
SELECT COUNT(*) AS n_order_status_delivered_without_date FROM orders WHERE order_status='delivered' AND order_delivered_customer_date IS NULL;
