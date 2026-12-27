-- Finding 2: freight values spike in June to August 2018.
-- Unit: order item (duplicate item rows removed with DISTINCT; 7,925 exact copies found).
-- Valid orders = not canceled or unavailable.
-- 2a: items with freight above R$1,000 by month (normal max elsewhere is far lower)
WITH it AS (SELECT DISTINCT * FROM items)
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') ym, COUNT(*) items_freight_over_1000,
  COUNT(DISTINCT it.seller_id) sellers, ROUND(SUM(it.freight_value),0) freight_in_those_rows
FROM it JOIN orders o USING(order_id)
WHERE it.freight_value>1000 GROUP BY 1 ORDER BY 1;

-- 2b: monthly freight and freight-to-price ratio (valid orders)
WITH it AS (SELECT DISTINCT * FROM items),
o AS (SELECT * FROM orders WHERE order_status NOT IN ('canceled','unavailable'))
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') ym, COUNT(*) items, ROUND(AVG(it.freight_value),2) avg_freight,
  ROUND(MEDIAN(it.freight_value),2) median_freight, ROUND(AVG(it.freight_value/it.price),3) freight_to_price,
  ROUND(SUM(it.freight_value),0) freight_total
FROM o JOIN it USING(order_id) WHERE o.order_purchase_timestamp>='2017-01-01' AND o.order_purchase_timestamp<'2018-09-01'
GROUP BY 1 ORDER BY 1;

-- 2c: total freight and GMV with and without the outlier rows (valid orders, 2018-06 to 2018-08)
WITH it AS (SELECT DISTINCT * FROM items),
o AS (SELECT * FROM orders WHERE order_status NOT IN ('canceled','unavailable') AND order_purchase_timestamp>='2018-06-01' AND order_purchase_timestamp<'2018-09-01')
SELECT COUNT(*) items, ROUND(SUM(it.price),0) item_rev,
  ROUND(SUM(it.freight_value),0) freight_all,
  ROUND(SUM(CASE WHEN it.freight_value>1000 THEN it.freight_value ELSE 0 END),0) freight_over_1000,
  ROUND(SUM(CASE WHEN it.freight_value<=1000 THEN it.freight_value ELSE 0 END),0) freight_without_outliers,
  ROUND(100.0*SUM(CASE WHEN it.freight_value>1000 THEN it.freight_value ELSE 0 END)/SUM(it.freight_value),1) pct_freight_outliers
FROM o JOIN it USING(order_id);
