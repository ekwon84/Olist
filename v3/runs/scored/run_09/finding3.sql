-- Finding 3: almost no customers come back.
-- Unit: customers are identified by customer_unique_id (customer_id changes with each order in this dataset).
-- Window: all orders in the file (Sep 2016 - Oct 2018).
-- Part A: repeat-customer rate
WITH c AS (
  SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS n_orders
  FROM orders o JOIN customers c USING(customer_id)
  GROUP BY 1
)
SELECT COUNT(*) AS customers,
  SUM(CASE WHEN n_orders>1 THEN 1 ELSE 0 END) AS repeat_customers,
  ROUND(100.0*SUM(CASE WHEN n_orders>1 THEN 1 ELSE 0 END)/COUNT(*),2) AS repeat_pct,
  ROUND(AVG(n_orders),3) AS avg_orders_per_customer
FROM c;

-- Part B: distribution of orders per customer
WITH c AS (
  SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS n_orders
  FROM orders o JOIN customers c USING(customer_id) GROUP BY 1
)
SELECT CASE WHEN n_orders>=3 THEN '3 or more' ELSE CAST(n_orders AS VARCHAR) END AS orders_per_customer,
  COUNT(*) AS customers, ROUND(100.0*COUNT(*)/(SELECT COUNT(*) FROM c),2) AS pct_customers
FROM c GROUP BY 1 ORDER BY 1;

-- Part C: repeat rate for customers whose first order was in 2017 (enough time to return)
WITH first_order AS (
  SELECT c.customer_unique_id, MIN(o.order_purchase_timestamp) AS first_ts, COUNT(DISTINCT o.order_id) AS n_orders
  FROM orders o JOIN customers c USING(customer_id) GROUP BY 1
)
SELECT strftime(first_ts,'%Y') AS first_year, COUNT(*) AS customers,
  ROUND(100.0*SUM(CASE WHEN n_orders>1 THEN 1 ELSE 0 END)/COUNT(*),2) AS repeat_pct
FROM first_order GROUP BY 1 ORDER BY 1;
