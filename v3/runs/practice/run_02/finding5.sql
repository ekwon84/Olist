-- Finding 5: order volume and GMV peaked in March-May 2018 and fell in June-August 2018
-- Deduplicated items; canceled and unavailable orders excluded
WITH it AS (SELECT DISTINCT * FROM items),
m AS (
  SELECT strftime(o.order_purchase_timestamp, '%Y-%m') AS ym,
         COUNT(DISTINCT o.order_id) AS orders,
         ROUND(SUM(it.price), 0) AS item_gmv_brl
  FROM orders o JOIN it USING (order_id)
  WHERE o.order_status NOT IN ('canceled', 'unavailable')
  GROUP BY 1
)
SELECT * FROM m WHERE ym BETWEEN '2017-09' AND '2018-09' ORDER BY ym;

-- period comparison
WITH it AS (SELECT DISTINCT * FROM items),
p AS (
  SELECT CASE WHEN strftime(o.order_purchase_timestamp, '%Y-%m') IN ('2018-03','2018-04','2018-05') THEN 'Mar-May 2018'
              WHEN strftime(o.order_purchase_timestamp, '%Y-%m') IN ('2018-06','2018-07','2018-08') THEN 'Jun-Aug 2018' END AS period,
         o.order_id, it.price
  FROM orders o JOIN it USING (order_id)
  WHERE o.order_status NOT IN ('canceled', 'unavailable')
)
SELECT period, COUNT(DISTINCT order_id) AS orders, ROUND(SUM(price), 0) AS item_gmv_brl,
       ROUND(COUNT(DISTINCT order_id) / 3.0, 0) AS avg_orders_per_month
FROM p WHERE period IS NOT NULL GROUP BY 1 ORDER BY 1;

-- 2017 vs 2018 January-August comparison
WITH it AS (SELECT DISTINCT * FROM items)
SELECT strftime(o.order_purchase_timestamp, '%Y') AS yr, COUNT(DISTINCT o.order_id) AS orders, ROUND(SUM(it.price), 0) AS item_gmv_brl
FROM orders o JOIN it USING (order_id)
WHERE o.order_status NOT IN ('canceled', 'unavailable')
  AND strftime(o.order_purchase_timestamp, '%m') BETWEEN '01' AND '08'
  AND strftime(o.order_purchase_timestamp, '%Y') IN ('2017', '2018')
GROUP BY 1 ORDER BY 1;
