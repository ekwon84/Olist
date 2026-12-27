-- Finding 4: very low repeat purchase among customers
WITH k AS (
  SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS n_orders
  FROM orders o JOIN customers c USING (customer_id)
  GROUP BY c.customer_unique_id)
SELECT COUNT(*) AS unique_customers,
       COUNT(*) FILTER (WHERE n_orders > 1) AS repeat_customers,
       ROUND(100.0 * COUNT(*) FILTER (WHERE n_orders > 1) / COUNT(*), 2) AS repeat_pct,
       ROUND(AVG(n_orders), 3) AS avg_orders_per_customer
FROM k;
