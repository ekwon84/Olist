-- Finding 4: almost all customers buy only once.
-- Unit: customer_unique_id (one person across customer_id values). Orders counted as distinct order_id.
WITH per_customer AS (
  SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS n_orders
  FROM orders o JOIN customers c USING (customer_id)
  GROUP BY c.customer_unique_id
)
SELECT COUNT(*) AS unique_customers,
       COUNT(*) FILTER (WHERE n_orders = 1) AS one_order_customers,
       ROUND(100.0 * COUNT(*) FILTER (WHERE n_orders = 1) / COUNT(*), 2) AS pct_one_order,
       COUNT(*) FILTER (WHERE n_orders >= 2) AS repeat_customers,
       MAX(n_orders) AS max_orders_by_one_customer
FROM per_customer;
