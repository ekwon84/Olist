-- Finding 5: order volume rose through early 2018 and then fell back.
-- Unit: orders by purchase month, excluding canceled and unavailable orders.
-- Value is merchandise price only (duplicate item rows removed, freight excluded because of the freight outliers).
-- Months from 2017-09 to 2018-08 are shown; 2018-09 has one order and is excluded.
WITH it AS (SELECT DISTINCT * FROM items),
ord AS (SELECT * FROM orders WHERE order_status NOT IN ('canceled','unavailable'))
SELECT strftime(o.order_purchase_timestamp, '%Y-%m') AS ym,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(i.price), 0) AS merchandise_value_rs,
       ROUND(SUM(i.price) / COUNT(DISTINCT o.order_id), 2) AS value_per_order_rs
FROM ord o JOIN it i USING (order_id)
WHERE o.order_purchase_timestamp >= '2017-09-01' AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY 1
ORDER BY 1;

-- Average monthly orders: Jan-Apr 2018 vs Jun-Aug 2018 (May excluded from the comparison because of the duplicate rows)
WITH m AS (
  SELECT strftime(order_purchase_timestamp, '%Y-%m') AS ym, COUNT(*) AS orders
  FROM orders WHERE order_status NOT IN ('canceled','unavailable')
  AND order_purchase_timestamp >= '2018-01-01' AND order_purchase_timestamp < '2018-09-01'
  GROUP BY 1
)
SELECT ROUND(AVG(CASE WHEN ym BETWEEN '2018-01' AND '2018-04' THEN orders END), 0) AS avg_orders_jan_apr,
       ROUND(AVG(CASE WHEN ym BETWEEN '2018-06' AND '2018-08' THEN orders END), 0) AS avg_orders_jun_aug,
       ROUND(100.0 * (AVG(CASE WHEN ym BETWEEN '2018-06' AND '2018-08' THEN orders END) / AVG(CASE WHEN ym BETWEEN '2018-01' AND '2018-04' THEN orders END) - 1), 1) AS pct_change
FROM m;
