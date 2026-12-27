-- Finding 2: monthly order volume rose fast through 2017, then flattened from Jan 2018.
-- Row = order placed in the month. Excludes orders with status canceled or unavailable.
-- GMV = sum of item prices (R$, excludes freight), items deduplicated with DISTINCT.
-- Window: 2017-01 to 2018-08 (2016 is a handful of orders; 2018-09 onward is almost empty).

-- 2a. Monthly orders, item GMV and average item-order value
WITH it AS (SELECT DISTINCT * FROM items),
og AS (SELECT o.order_id, o.order_purchase_timestamp AS ts FROM orders o
       WHERE o.order_status NOT IN ('canceled', 'unavailable')
         AND o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-09-01'),
gm AS (SELECT og.order_id, og.ts, SUM(it.price) AS price FROM og LEFT JOIN it USING (order_id) GROUP BY 1, 2)
SELECT strftime(ts, '%Y-%m') AS ym,
       COUNT(*) AS orders,
       ROUND(SUM(price), 0) AS item_gmv_brl,
       ROUND(AVG(price), 2) AS avg_order_item_value_brl
FROM gm GROUP BY 1 ORDER BY 1;

-- 2b. Average monthly orders: Jan-Apr 2018 vs May-Aug 2018, and Nov 2017 peak
WITH og AS (SELECT strftime(order_purchase_timestamp, '%Y-%m') AS ym FROM orders
            WHERE order_status NOT IN ('canceled', 'unavailable')
              AND order_purchase_timestamp >= '2017-01-01' AND order_purchase_timestamp < '2018-09-01'),
m AS (SELECT ym, COUNT(*) AS n FROM og GROUP BY 1)
SELECT CASE WHEN ym BETWEEN '2018-01' AND '2018-04' THEN '2018 Jan-Apr'
            WHEN ym BETWEEN '2018-05' AND '2018-08' THEN '2018 May-Aug' END AS period,
       COUNT(*) AS months, ROUND(AVG(n), 0) AS avg_orders_per_month
FROM m WHERE ym >= '2018-01' GROUP BY 1 ORDER BY 1;

SELECT ym, n AS orders FROM (SELECT strftime(order_purchase_timestamp, '%Y-%m') AS ym, COUNT(*) AS n FROM orders
     WHERE order_status NOT IN ('canceled', 'unavailable') GROUP BY 1) WHERE ym = '2017-11';

-- 2c. Item GMV: Jan-Apr 2018 vs May-Aug 2018 (deduplicated, non-canceled)
WITH it AS (SELECT DISTINCT * FROM items)
SELECT CASE WHEN strftime(o.order_purchase_timestamp, '%m') <= '04' THEN '2018 Jan-Apr' ELSE '2018 May-Aug' END AS period,
       COUNT(DISTINCT o.order_id) AS orders, ROUND(SUM(it.price), 0) AS item_gmv_brl
FROM orders o JOIN it USING (order_id)
WHERE o.order_status NOT IN ('canceled', 'unavailable')
  AND o.order_purchase_timestamp >= '2018-01-01' AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY 1 ORDER BY 1;
