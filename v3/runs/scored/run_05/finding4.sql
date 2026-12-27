-- Finding 4: customers rarely come back
-- Customers (by unique id) bucketed by number of non-canceled, non-unavailable orders
WITH per_customer AS (
  SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS n_orders
  FROM orders o JOIN customers c USING (customer_id)
  WHERE o.order_status NOT IN ('canceled', 'unavailable')
  GROUP BY 1
)
SELECT CASE WHEN n_orders = 1 THEN '1 order' WHEN n_orders = 2 THEN '2 orders' ELSE '3+ orders' END AS bucket,
       COUNT(*) AS customers,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_customers
FROM per_customer GROUP BY 1 ORDER BY MIN(n_orders);

-- Total unique customers and the repeat rate
SELECT COUNT(*) AS unique_customers,
       SUM(CASE WHEN n_orders > 1 THEN 1 ELSE 0 END) AS repeat_customers,
       ROUND(100.0 * AVG(CASE WHEN n_orders > 1 THEN 1 ELSE 0 END), 2) AS repeat_pct
FROM (
  SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS n_orders
  FROM orders o JOIN customers c USING (customer_id)
  WHERE o.order_status NOT IN ('canceled', 'unavailable')
  GROUP BY 1
);
