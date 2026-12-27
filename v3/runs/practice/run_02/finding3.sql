-- Finding 3: almost all customers buy only once
WITH cu AS (
  SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS n_orders
  FROM orders o JOIN customers c USING (customer_id)
  GROUP BY 1
)
SELECT CASE WHEN n_orders = 1 THEN 'one order' ELSE 'repeat (2+ orders)' END AS segment,
       COUNT(*) AS customers,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_customers
FROM cu GROUP BY 1 ORDER BY 1;

-- revenue share of repeat vs one-time customers (item GMV, deduplicated, excluding canceled/unavailable)
WITH cu AS (
  SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS n_orders
  FROM orders o JOIN customers c USING (customer_id) GROUP BY 1
),
rev AS (
  SELECT c.customer_unique_id, SUM(i.price) AS gmv
  FROM (SELECT DISTINCT * FROM items) i
  JOIN orders o USING (order_id)
  JOIN customers c USING (customer_id)
  WHERE o.order_status NOT IN ('canceled', 'unavailable')
  GROUP BY 1
)
SELECT CASE WHEN cu.n_orders > 1 THEN 'repeat' ELSE 'one-time' END AS segment,
       COUNT(*) AS customers,
       ROUND(SUM(rev.gmv), 0) AS item_gmv_brl,
       ROUND(100.0 * SUM(rev.gmv) / SUM(SUM(rev.gmv)) OVER (), 1) AS pct_gmv
FROM cu JOIN rev USING (customer_unique_id) GROUP BY 1 ORDER BY 1;
