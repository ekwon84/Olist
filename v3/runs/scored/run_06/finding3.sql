-- Finding 3: almost no customers come back.
-- Unit: unique customer (customer_unique_id). Valid orders = not canceled or unavailable.
-- Shows how many customers ordered once vs more than once, 2016-09 to 2018-10 (full extract).
WITH o AS (
  SELECT o.order_id, c.customer_unique_id FROM orders o JOIN customers c USING(customer_id)
  WHERE o.order_status NOT IN ('canceled','unavailable')),
cc AS (SELECT customer_unique_id, COUNT(*) n_orders FROM o GROUP BY 1)
SELECT CASE WHEN n_orders=1 THEN '1 order' WHEN n_orders=2 THEN '2 orders' ELSE '3+ orders' END orders_bucket,
  COUNT(*) customers, ROUND(100.0*COUNT(*)/(SELECT COUNT(*) FROM cc),2) pct_customers
FROM cc GROUP BY 1 ORDER BY 1;

-- Repeat rate among customers whose first order was in 2017 (had time to return)
WITH o AS (
  SELECT o.order_id, c.customer_unique_id, o.order_purchase_timestamp ts FROM orders o JOIN customers c USING(customer_id)
  WHERE o.order_status NOT IN ('canceled','unavailable')),
first_ord AS (SELECT customer_unique_id, MIN(ts) first_ts, COUNT(*) n_orders FROM o GROUP BY 1)
SELECT COUNT(*) customers_first_2017, SUM(CASE WHEN n_orders>=2 THEN 1 ELSE 0 END) repeat_customers,
  ROUND(100.0*SUM(CASE WHEN n_orders>=2 THEN 1 ELSE 0 END)/COUNT(*),2) repeat_pct
FROM first_ord WHERE first_ts>='2017-01-01' AND first_ts<'2018-01-01';
