-- Finding 1: order volume and item GMV growth, and the plateau in 2018
-- Row = order (orders table), joined to de-duplicated items (SELECT DISTINCT *).
-- Excludes canceled and unavailable orders. GMV = sum of item price (excludes freight,
-- because freight is distorted in Jun-Aug 2018, see finding5.sql).
-- Window: complete months Jan 2017 - Aug 2018 (Sep-Oct 2018 have only 5 orders).
WITH base AS (
  SELECT o.order_id, o.order_purchase_timestamp AS ts, i.price
  FROM orders o
  JOIN (SELECT DISTINCT * FROM items) i USING (order_id)
  WHERE o.order_status NOT IN ('canceled','unavailable')
),
monthly AS (
  SELECT strftime(ts,'%Y-%m') AS m,
         count(DISTINCT order_id) AS orders,
         round(sum(price),0) AS item_gmv
  FROM base
  WHERE ts >= '2017-01-01' AND ts < '2018-09-01'
  GROUP BY 1
)
SELECT * FROM monthly ORDER BY m;

-- Summary: Jan-Aug 2017 vs Jan-Aug 2018 totals
WITH base AS (
  SELECT o.order_id, o.order_purchase_timestamp AS ts, i.price
  FROM orders o
  JOIN (SELECT DISTINCT * FROM items) i USING (order_id)
  WHERE o.order_status NOT IN ('canceled','unavailable')
)
SELECT CASE WHEN ts >= '2017-01-01' AND ts < '2017-09-01' THEN 'Jan-Aug 2017'
            WHEN ts >= '2018-01-01' AND ts < '2018-09-01' THEN 'Jan-Aug 2018' END AS period,
       count(DISTINCT order_id) AS orders,
       round(sum(price),0) AS item_gmv
FROM base
WHERE (ts >= '2017-01-01' AND ts < '2017-09-01') OR (ts >= '2018-01-01' AND ts < '2018-09-01')
GROUP BY 1 ORDER BY 1;

-- Summary: year-on-year growth by season, Jan-May and Jun-Aug
WITH o AS (
  SELECT order_id, order_purchase_timestamp AS ts FROM orders
  WHERE order_status NOT IN ('canceled','unavailable')
),
m AS (SELECT strftime(ts,'%Y-%m') mo, count(*) n FROM o GROUP BY 1)
SELECT 'Jan-May 2017' p, sum(n) orders FROM m WHERE mo BETWEEN '2017-01' AND '2017-05'
UNION ALL SELECT 'Jan-May 2018', sum(n) FROM m WHERE mo BETWEEN '2018-01' AND '2018-05'
UNION ALL SELECT 'Jun-Aug 2017', sum(n) FROM m WHERE mo BETWEEN '2017-06' AND '2017-08'
UNION ALL SELECT 'Jun-Aug 2018', sum(n) FROM m WHERE mo BETWEEN '2018-06' AND '2018-08'
UNION ALL SELECT 'Mar-May 2018 monthly avg', round(sum(n)/3.0,0) FROM m WHERE mo BETWEEN '2018-03' AND '2018-05'
UNION ALL SELECT 'Jun-Aug 2018 monthly avg', round(sum(n)/3.0,0) FROM m WHERE mo BETWEEN '2018-06' AND '2018-08';

-- Summary: monthly average item GMV, Mar-May 2018 vs Jun-Aug 2018
WITH base AS (
  SELECT o.order_id, o.order_purchase_timestamp AS ts, i.price
  FROM orders o JOIN (SELECT DISTINCT * FROM items) i USING (order_id)
  WHERE o.order_status NOT IN ('canceled','unavailable')
),
mm AS (SELECT strftime(ts,'%Y-%m') AS m, sum(price) AS gmv, count(DISTINCT order_id) AS orders FROM base GROUP BY 1)
SELECT 'Mar-May 2018' AS p, round(sum(gmv)/3,0) AS avg_monthly_gmv, round(sum(orders)/3,0) AS avg_monthly_orders
FROM mm WHERE m BETWEEN '2018-03' AND '2018-05'
UNION ALL
SELECT 'Jun-Aug 2018', round(sum(gmv)/3,0), round(sum(orders)/3,0)
FROM mm WHERE m BETWEEN '2018-06' AND '2018-08';
