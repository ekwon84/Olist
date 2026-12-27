-- Finding 5: repeat purchase share (customers identified by customer_unique_id, delivered orders)
WITH c AS (
  SELECT cu.customer_unique_id, COUNT(DISTINCT o.order_id) AS n_orders, SUM(i.price+i.freight_value) AS spend
  FROM orders o JOIN customers cu USING(customer_id) JOIN items i USING(order_id)
  WHERE o.order_status='delivered' GROUP BY 1)
SELECT CASE WHEN n_orders=1 THEN 'one order' ELSE 'repeat' END AS segment,
       COUNT(*) AS customers,
       ROUND(100.0*COUNT(*)/SUM(COUNT(*)) OVER (),2) AS pct_customers,
       ROUND(SUM(spend),0) AS revenue,
       ROUND(100.0*SUM(spend)/SUM(SUM(spend)) OVER (),1) AS pct_revenue
FROM c GROUP BY 1 ORDER BY 1;

-- Orders per customer distribution
WITH c AS (
  SELECT cu.customer_unique_id, COUNT(DISTINCT o.order_id) AS n_orders
  FROM orders o JOIN customers cu USING(customer_id) WHERE o.order_status='delivered' GROUP BY 1)
SELECT n_orders, COUNT(*) AS customers FROM c GROUP BY 1 ORDER BY 1 LIMIT 6;
