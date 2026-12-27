-- Finding 5: freight values in Jun-Aug 2018 are far above their normal level
-- Row = de-duplicated order item (orders not canceled or unavailable).
-- "Implausible" freight = freight_value greater than the item price (freight above the price of the item).
-- Medians are used alongside means because a few extreme rows drive the mean.
WITH it AS (
  SELECT strftime(o.order_purchase_timestamp,'%Y-%m') AS m, i.order_id, i.order_item_id,
         i.seller_id, i.price, i.freight_value
  FROM orders o JOIN (SELECT DISTINCT * FROM items) i USING (order_id)
  WHERE o.order_status NOT IN ('canceled','unavailable')
    AND o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-09-01'
)
-- Monthly freight profile
SELECT m,
       count(*) AS items,
       round(avg(freight_value),2) AS avg_freight,
       round(median(freight_value),2) AS median_freight,
       round(max(freight_value),0) AS max_freight,
       sum(CASE WHEN freight_value > price THEN 1 ELSE 0 END) AS freight_above_price,
       round(100.0*avg(CASE WHEN freight_value > price THEN 1 ELSE 0 END),2) AS freight_above_price_pct,
       round(sum(freight_value),0) AS total_freight
FROM it GROUP BY 1 ORDER BY 1;

-- Jan-May 2018 vs Jun-Aug 2018 summary
WITH it AS (
  SELECT CASE WHEN o.order_purchase_timestamp >= '2018-01-01' AND o.order_purchase_timestamp < '2018-06-01' THEN 'Jan-May 2018'
              WHEN o.order_purchase_timestamp >= '2018-06-01' AND o.order_purchase_timestamp < '2018-09-01' THEN 'Jun-Aug 2018' END AS p,
         i.price, i.freight_value, i.seller_id
  FROM orders o JOIN (SELECT DISTINCT * FROM items) i USING (order_id)
  WHERE o.order_status NOT IN ('canceled','unavailable')
    AND o.order_purchase_timestamp >= '2018-01-01' AND o.order_purchase_timestamp < '2018-09-01'
)
SELECT p, count(*) items, round(avg(freight_value),2) avg_freight,
       round(100.0*avg(CASE WHEN freight_value > price THEN 1 ELSE 0 END),2) freight_above_price_pct,
       round(sum(freight_value),0) total_freight,
       round(sum(freight_value)/sum(price),3) freight_to_price_ratio
FROM it WHERE p IS NOT NULL GROUP BY 1 ORDER BY 1;

-- Concentration of excess freight: items with freight above 1,000 reais, by seller (Jun-Aug 2018)
WITH x AS (
  SELECT i.seller_id, i.freight_value, i.price
  FROM orders o JOIN (SELECT DISTINCT * FROM items) i USING (order_id)
  WHERE o.order_status NOT IN ('canceled','unavailable')
    AND o.order_purchase_timestamp >= '2018-06-01' AND o.order_purchase_timestamp < '2018-09-01'
    AND i.freight_value > 1000
)
SELECT seller_id, count(*) AS items_over_1000_freight, round(sum(freight_value),0) AS freight_sum, round(avg(price),0) AS avg_price
FROM x GROUP BY 1 ORDER BY 2 DESC LIMIT 10;

-- Count of such items and sellers overall (Jun-Aug 2018)
SELECT count(*) AS items_over_1000_freight,
       count(DISTINCT seller_id) AS sellers
FROM (SELECT i.seller_id, i.freight_value
      FROM orders o JOIN (SELECT DISTINCT * FROM items) i USING (order_id)
      WHERE o.order_status NOT IN ('canceled','unavailable')
        AND o.order_purchase_timestamp >= '2018-06-01' AND o.order_purchase_timestamp < '2018-09-01'
        AND i.freight_value > 1000);

-- Freight to price ratio by price band in clean months (Jan-May 2018), for the normal freight burden
SELECT CASE WHEN i.price < 50 THEN '1 under 50'
            WHEN i.price < 100 THEN '2 50-99'
            WHEN i.price < 200 THEN '3 100-199'
            ELSE '4 200+' END AS price_band,
       count(*) AS items,
       round(median(i.freight_value/i.price),3) AS median_freight_to_price,
       round(avg(i.freight_value),2) AS avg_freight
FROM orders o JOIN (SELECT DISTINCT * FROM items) i USING (order_id)
WHERE o.order_status NOT IN ('canceled','unavailable')
  AND o.order_purchase_timestamp >= '2018-01-01' AND o.order_purchase_timestamp < '2018-06-01'
GROUP BY 1 ORDER BY 1;

-- Excess freight in Jun-Aug 2018 against the Jan-May 2018 average freight per item
WITH base AS (
  SELECT CASE WHEN o.order_purchase_timestamp < '2018-06-01' THEN 'base' ELSE 'anomaly' END AS p, i.freight_value
  FROM orders o JOIN (SELECT DISTINCT * FROM items) i USING (order_id)
  WHERE o.order_status NOT IN ('canceled','unavailable')
    AND o.order_purchase_timestamp >= '2018-01-01' AND o.order_purchase_timestamp < '2018-09-01'
),
s AS (
  SELECT p, count(*) n, sum(freight_value) total, avg(freight_value) avg_f FROM base GROUP BY 1
)
SELECT round(sum(CASE WHEN p='anomaly' THEN total END),0) AS actual_freight_jun_aug,
       round(sum(CASE WHEN p='anomaly' THEN n END) * (SELECT avg_f FROM s WHERE p='base'),0) AS expected_at_base_rate,
       round(sum(CASE WHEN p='anomaly' THEN total END) - sum(CASE WHEN p='anomaly' THEN n END) * (SELECT avg_f FROM s WHERE p='base'),0) AS excess_freight
FROM s;

-- Payment check: do customers pay the inflated freight? Orders with at least one item freight above 1,000
WITH oi AS (
  SELECT o.order_id, o.order_purchase_timestamp AS ts, sum(i.price) AS p, sum(i.freight_value) AS f, max(i.freight_value) AS mf
  FROM orders o JOIN (SELECT DISTINCT * FROM items) i USING (order_id)
  WHERE o.order_status NOT IN ('canceled','unavailable')
  GROUP BY 1,2
),
pay AS (SELECT order_id, sum(payment_value) AS pv FROM payments GROUP BY 1)
SELECT CASE WHEN oi.mf > 1000 THEN 'order with freight above 1000' ELSE 'all other orders' END AS grp,
       count(*) AS orders,
       round(avg(oi.f),2) AS avg_recorded_freight,
       round(avg(pay.pv - oi.p),2) AS avg_paid_minus_item_price,
       round(avg(CASE WHEN abs(pay.pv - (oi.p + oi.f)) < 1 THEN 1 ELSE 0 END)*100,1) AS pct_paid_matches_recorded_freight
FROM oi JOIN pay USING (order_id)
WHERE oi.ts >= '2018-06-01' AND oi.ts < '2018-09-01'
GROUP BY 1 ORDER BY 1;
