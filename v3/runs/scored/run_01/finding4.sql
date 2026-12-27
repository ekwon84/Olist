-- Finding 4: almost no customers buy twice
WITH c AS (
  SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) orders
  FROM orders o JOIN customers c USING(customer_id)
  GROUP BY 1)
SELECT COUNT(*) unique_customers,
       SUM(CASE WHEN orders>1 THEN 1 ELSE 0 END) repeat_customers,
       ROUND(AVG(CASE WHEN orders>1 THEN 1.0 ELSE 0 END),4) repeat_rate,
       ROUND(AVG(orders),4) avg_orders_per_customer
FROM c;
