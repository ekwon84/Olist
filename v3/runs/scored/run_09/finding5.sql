-- Finding 5: two data problems in the items table change the totals managers would read.
-- Unit: one row = one item (order_id, order_item_id).
-- Problem A: exact duplicate item rows. All 7,925 extra copies fall in May 2018.
-- Problem B: freight_value far above price for about 1,575 items in Jun-Aug 2018.
-- Part A: raw vs de-duplicated items by month, May-Aug 2018 (and the total Jan 2017 - Aug 2018)
WITH raw AS (
  SELECT strftime(o.order_purchase_timestamp,'%Y-%m') AS month, i.price, i.freight_value
  FROM items i JOIN orders o USING(order_id)
  WHERE o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-09-01'
), ded AS (
  SELECT strftime(o.order_purchase_timestamp,'%Y-%m') AS month, d.price, d.freight_value
  FROM (SELECT DISTINCT * FROM items) d JOIN orders o USING(order_id)
  WHERE o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-09-01'
)
SELECT r.month, COUNT(*) AS raw_rows, COUNT(*) - (SELECT COUNT(*) FROM ded x WHERE x.month=r.month) AS extra_rows,
  ROUND(SUM(r.price),0) AS raw_price, ROUND((SELECT SUM(x.price) FROM ded x WHERE x.month=r.month),0) AS dedup_price,
  ROUND(SUM(r.freight_value),0) AS raw_freight, ROUND((SELECT SUM(x.freight_value) FROM ded x WHERE x.month=r.month),0) AS dedup_freight
FROM raw r GROUP BY r.month HAVING COUNT(*) <> (SELECT COUNT(*) FROM ded x WHERE x.month=r.month)
   OR r.month >= '2018-06' ORDER BY r.month;

-- Part B: totals Jan 2017 - Aug 2018, raw vs de-duplicated
SELECT 'raw' AS version, COUNT(*) AS item_rows, ROUND(SUM(i.price),0) AS price, ROUND(SUM(i.freight_value),0) AS freight
FROM items i JOIN orders o USING(order_id) WHERE o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-09-01'
UNION ALL
SELECT 'de-duplicated', COUNT(*), ROUND(SUM(d.price),0), ROUND(SUM(d.freight_value),0)
FROM (SELECT DISTINCT * FROM items) d JOIN orders o USING(order_id) WHERE o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-09-01';

-- Part C: freight-to-price ratio by month, de-duplicated items (shows the jump in Jun-Aug 2018)
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') AS month, COUNT(*) AS items,
  SUM(CASE WHEN d.freight_value > d.price THEN 1 ELSE 0 END) AS freight_above_price,
  ROUND(MEDIAN(d.freight_value),2) AS median_freight,
  ROUND(SUM(d.freight_value)/SUM(d.price),3) AS freight_to_price
FROM (SELECT DISTINCT * FROM items) d JOIN orders o USING(order_id)
WHERE o.order_purchase_timestamp >= '2018-03-01' AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY 1 ORDER BY 1;

-- Part D: Jun-Aug 2018 items with freight above price, and freight above a 20%-of-price benchmark
WITH d AS (SELECT DISTINCT * FROM items), j AS (
  SELECT d.price, d.freight_value FROM d JOIN orders o USING(order_id)
  WHERE o.order_purchase_timestamp >= '2018-06-01' AND o.order_purchase_timestamp < '2018-09-01')
SELECT COUNT(*) AS items_jun_aug,
  SUM(CASE WHEN freight_value > price THEN 1 ELSE 0 END) AS freight_above_price,
  ROUND(SUM(freight_value),0) AS total_freight,
  ROUND(SUM(CASE WHEN freight_value > price THEN freight_value - 0.2*price ELSE 0 END),0) AS excess_freight_vs_20pct
FROM j;
