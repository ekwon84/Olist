-- Supporting queries (not findings). Run with run_sql.
-- 1. Median freight and price of the Jun-Aug 2018 items with freight above price, vs the other Jun-Aug 2018 items
WITH d AS (SELECT DISTINCT * FROM items), j AS (
  SELECT d.price, d.freight_value, (d.freight_value > d.price) AS anomaly
  FROM d JOIN orders o USING(order_id)
  WHERE o.order_purchase_timestamp >= '2018-06-01' AND o.order_purchase_timestamp < '2018-09-01')
SELECT anomaly, COUNT(*) AS items, ROUND(MEDIAN(freight_value),2) AS median_freight, ROUND(MEDIAN(price),2) AS median_price
FROM j GROUP BY 1 ORDER BY 1;

-- 2. Orders not delivered and not canceled/unavailable (possible stale statuses), all years
SELECT order_status, COUNT(*) AS orders FROM orders
WHERE order_status NOT IN ('delivered','canceled','unavailable') GROUP BY 1 ORDER BY 2 DESC;

-- 3. Orders with status canceled or unavailable
SELECT order_status, COUNT(*) AS orders, ROUND(100.0*COUNT(*)/(SELECT COUNT(*) FROM orders),2) AS pct FROM orders
WHERE order_status IN ('canceled','unavailable') GROUP BY 1;

-- 4. Payments: credit card installments (Sep 2016 - Oct 2018)
SELECT payment_type, COUNT(DISTINCT order_id) AS orders, ROUND(AVG(payment_installments),2) AS avg_installments,
  ROUND(100.0*AVG(CASE WHEN payment_installments>1 THEN 1 ELSE 0 END),1) AS pct_multi_installment
FROM payments GROUP BY 1 ORDER BY 2 DESC;

-- 5. Seller concentration and top categories (de-duplicated items, Jan 2017 - Aug 2018, GMV = item price)
WITH d AS (SELECT DISTINCT * FROM items), s AS (
  SELECT d.seller_id, SUM(d.price) AS g FROM d JOIN orders o USING(order_id)
  WHERE o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-09-01' GROUP BY 1)
SELECT COUNT(*) AS sellers, ROUND(100*SUM(CASE WHEN rn<=10 THEN g ELSE 0 END)/SUM(g),1) AS top10_share_pct,
  ROUND(100*SUM(CASE WHEN rn<=100 THEN g ELSE 0 END)/SUM(g),1) AS top100_share_pct
FROM (SELECT g, ROW_NUMBER() OVER (ORDER BY g DESC) rn FROM s) x;

-- 6. Review row counts: reviews has more rows than distinct review_id or orders
SELECT COUNT(*) AS review_rows, COUNT(DISTINCT review_id) AS distinct_review_ids, COUNT(DISTINCT order_id) AS orders_with_review FROM reviews;

-- 7. Duplicate item rows overall (exact copies)
SELECT COUNT(*) AS item_rows, COUNT(*) - (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM items)) AS exact_duplicate_rows FROM items;

-- 8. Seller location: share of sellers in SP, and share of items (Jan 2017 - Aug 2018, de-duplicated) sold by SP sellers
SELECT seller_state='SP' AS sp_seller, COUNT(*) AS sellers, ROUND(100.0*COUNT(*)/(SELECT COUNT(*) FROM sellers),1) AS pct_sellers FROM sellers GROUP BY 1;
SELECT ROUND(100.0*AVG(CASE WHEN s.seller_state='SP' THEN 1 ELSE 0 END),1) AS pct_items_from_sp_sellers
FROM (SELECT DISTINCT * FROM items) i JOIN sellers s USING(seller_id) JOIN orders o USING(order_id)
WHERE o.order_purchase_timestamp>='2017-01-01' AND o.order_purchase_timestamp<'2018-09-01';

-- 9. Late rate and delivery time by region, Q1 2018 vs Jun-Aug 2018 (delivered orders only)
SELECT CASE WHEN c.customer_state='SP' THEN 'SP' ELSE 'Rest' END AS reg,
 CASE WHEN o.order_purchase_timestamp < '2018-04-01' THEN 'Q1 18' ELSE 'Jun-Aug 18' END AS per,
 COUNT(*) AS n, ROUND(100.0*AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END),1) AS late_pct,
 ROUND(AVG(date_diff('day', o.order_purchase_timestamp, o.order_delivered_customer_date)),1) AS avg_days_to_deliver
FROM orders o JOIN customers c USING(customer_id)
WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL
  AND ((o.order_purchase_timestamp >= '2018-01-01' AND o.order_purchase_timestamp < '2018-04-01') OR (o.order_purchase_timestamp >= '2018-06-01' AND o.order_purchase_timestamp < '2018-09-01'))
GROUP BY 1,2 ORDER BY 1,2;
