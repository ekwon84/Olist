-- Finding 3: order volume has plateaued in 2018 after strong 2017 growth
-- Monthly orders (all statuses except canceled and unavailable) and item revenue
-- Item revenue for May 2018 is inflated by duplicate rows (see finding5.sql); order counts are not affected
SELECT strftime(order_purchase_timestamp, '%Y-%m') AS ym,
       COUNT(*) AS orders
FROM orders
WHERE order_status NOT IN ('canceled', 'unavailable')
  AND order_purchase_timestamp >= '2017-01-01' AND order_purchase_timestamp < '2018-09-01'
GROUP BY ym ORDER BY ym;

-- Yearly summary: 2017 full year vs 2018 Jan-Aug
SELECT period, orders, ROUND(orders / months, 0) AS avg_orders_per_month
FROM (
  SELECT CASE WHEN order_purchase_timestamp < '2018-01-01' THEN '2017' ELSE '2018 Jan-Aug' END AS period,
         COUNT(*) AS orders,
         CASE WHEN order_purchase_timestamp < '2018-01-01' THEN 12.0 ELSE 8.0 END AS months
  FROM orders
  WHERE order_status NOT IN ('canceled', 'unavailable')
    AND order_purchase_timestamp >= '2017-01-01' AND order_purchase_timestamp < '2018-09-01'
  GROUP BY period, months
) t ORDER BY period;

-- Average monthly orders: Jan-Mar 2018 vs Jun-Aug 2018
SELECT CASE WHEN order_purchase_timestamp < '2018-04-01' THEN 'Jan-Mar 2018' ELSE 'Jun-Aug 2018' END AS period,
       ROUND(COUNT(*) / 3.0, 0) AS avg_orders_per_month
FROM orders
WHERE order_status NOT IN ('canceled', 'unavailable')
  AND ((order_purchase_timestamp >= '2018-01-01' AND order_purchase_timestamp < '2018-04-01')
    OR (order_purchase_timestamp >= '2018-06-01' AND order_purchase_timestamp < '2018-09-01'))
GROUP BY 1 ORDER BY 1;
