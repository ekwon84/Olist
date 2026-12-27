-- Finding 3: repeat purchase rate (one row per unique customer)
SELECT COUNT(*) AS unique_customers,
       SUM(CASE WHEN n = 1 THEN 1 ELSE 0 END) AS ordered_once,
       ROUND(SUM(CASE WHEN n = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS pct_ordered_once,
       SUM(CASE WHEN n >= 2 THEN 1 ELSE 0 END) AS ordered_2_plus,
       ROUND(SUM(CASE WHEN n >= 2 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS pct_2_plus
FROM (SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS n
      FROM customers c JOIN orders o USING(customer_id)
      GROUP BY 1) t;
