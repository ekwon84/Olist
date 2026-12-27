-- Finding 2: late deliveries are concentrated in a small set of sellers
-- Late-delivery concentration by seller (delivered orders, sellers with 100+ delivered orders)
WITH so AS (
  SELECT DISTINCT i.seller_id, i.order_id
  FROM items i JOIN orders o ON o.order_id=i.order_id
  WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL
), flag AS (
  SELECT so.seller_id, so.order_id,
         CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END AS late
  FROM so JOIN orders o ON o.order_id=so.order_id
), agg AS (
  SELECT seller_id, COUNT(*) AS orders, SUM(late) AS late_orders, AVG(late) AS late_rate
  FROM flag GROUP BY 1 HAVING COUNT(*)>=100
), ranked AS (
  SELECT *, ROW_NUMBER() OVER (ORDER BY late_orders DESC) AS rk FROM agg
)
SELECT (SELECT COUNT(*) FROM agg) AS sellers_100plus,
       ROUND(100.0*AVG(late_rate),2) AS avg_seller_late_pct,
       (SELECT ROUND(100.0*SUM(late_orders)/SUM(orders),2) FROM agg) AS overall_late_pct_100plus_sellers,
       ROUND(100.0*SUM(CASE WHEN rk<=20 THEN late_orders ELSE 0 END)/SUM(late_orders),2) AS top20_sellers_share_of_late_orders_pct,
       ROUND(MAX(late_rate)*100,2) AS max_seller_late_pct
FROM ranked;
