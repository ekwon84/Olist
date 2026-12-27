-- Finding 4: revenue depends on few sellers and few customers come back
-- Seller concentration: share of item revenue from top 10 and top 50 sellers, and seller count
WITH s AS (
  SELECT seller_id, SUM(price) AS rev FROM items GROUP BY 1
), ranked AS (
  SELECT seller_id, rev, ROW_NUMBER() OVER (ORDER BY rev DESC) AS rk FROM s
)
SELECT COUNT(*) AS sellers_with_sales,
       ROUND(100.0*SUM(CASE WHEN rk<=10 THEN rev ELSE 0 END)/SUM(rev),2) AS top10_share_pct,
       ROUND(100.0*SUM(CASE WHEN rk<=50 THEN rev ELSE 0 END)/SUM(rev),2) AS top50_share_pct,
       ROUND(100.0*SUM(CASE WHEN rk<=ROUND(0.2*(SELECT COUNT(*) FROM s)) THEN rev ELSE 0 END)/SUM(rev),2) AS top20pct_sellers_share_pct
FROM ranked;
-- Repeat purchase rate by unique customer
WITH c AS (
  SELECT cu.customer_unique_id, COUNT(DISTINCT o.order_id) AS orders
  FROM orders o JOIN customers cu ON cu.customer_id = o.customer_id
  GROUP BY 1
)
SELECT COUNT(*) AS unique_customers,
       SUM(CASE WHEN orders>1 THEN 1 ELSE 0 END) AS repeat_customers,
       ROUND(100.0*AVG(CASE WHEN orders>1 THEN 1 ELSE 0 END),2) AS repeat_pct,
       ROUND(AVG(orders),3) AS avg_orders_per_customer
FROM c;
