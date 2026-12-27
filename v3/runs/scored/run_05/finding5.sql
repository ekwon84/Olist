-- Finding 5: data integrity problems that distort revenue and freight reporting

-- (a) Exact duplicate item rows by month (identical order_id, order_item_id, product, seller, ship date, price and freight)
WITH all_rows AS (
  SELECT i.*, o.order_purchase_timestamp FROM items i JOIN orders o USING (order_id)
),
dedup AS (SELECT DISTINCT * FROM all_rows)
SELECT strftime(a.order_purchase_timestamp, '%Y-%m') AS ym,
       COUNT(*) AS item_rows_raw,
       (SELECT COUNT(*) FROM dedup d WHERE strftime(d.order_purchase_timestamp, '%Y-%m') = strftime(a.order_purchase_timestamp, '%Y-%m')) AS item_rows_dedup,
       ROUND(SUM(a.price), 0) AS item_revenue_raw
FROM all_rows a
GROUP BY ym
HAVING COUNT(*) > (SELECT COUNT(*) FROM dedup d WHERE strftime(d.order_purchase_timestamp, '%Y-%m') = strftime(a.order_purchase_timestamp, '%Y-%m'))
ORDER BY ym;

-- (a2) May 2018 raw vs de-duplicated item revenue
WITH all_rows AS (
  SELECT i.*, o.order_purchase_timestamp FROM items i JOIN orders o USING (order_id)
  WHERE o.order_purchase_timestamp >= '2018-05-01' AND o.order_purchase_timestamp < '2018-06-01'
),
dedup AS (SELECT DISTINCT order_id, order_item_id, product_id, seller_id, shipping_limit_date, price, freight_value FROM all_rows)
SELECT (SELECT COUNT(*) FROM all_rows) AS rows_raw,
       (SELECT COUNT(*) FROM dedup) AS rows_dedup,
       ROUND((SELECT SUM(price) FROM all_rows), 0) AS revenue_raw,
       ROUND((SELECT SUM(price) FROM dedup), 0) AS revenue_dedup;

-- (b) Jun-Aug 2018: freight values implausibly high (per item, freight above R$1,000)
SELECT strftime(o.order_purchase_timestamp, '%Y-%m') AS ym,
       COUNT(*) AS items,
       SUM(CASE WHEN i.freight_value > 1000 THEN 1 ELSE 0 END) AS items_freight_over_1000,
       COUNT(DISTINCT CASE WHEN i.freight_value > 1000 THEN i.seller_id END) AS sellers_affected,
       ROUND(AVG(i.freight_value), 2) AS avg_freight,
       ROUND(100.0 * SUM(i.freight_value) / SUM(i.price), 1) AS freight_pct_of_price
FROM items i JOIN orders o USING (order_id)
WHERE o.order_status NOT IN ('canceled', 'unavailable')
  AND o.order_purchase_timestamp >= '2018-05-01' AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY ym ORDER BY ym;

-- (c) Freight outlier rows by seller state
SELECT s.seller_state, COUNT(*) AS items_freight_over_1000, ROUND(SUM(i.freight_value), 0) AS freight_sum
FROM items i JOIN sellers s USING (seller_id)
WHERE i.freight_value > 1000
GROUP BY 1 ORDER BY 2 DESC;

-- (d) Jun-Aug 2018 freight: totals with and without the implausible rows (freight above R$1,000)
SELECT CASE WHEN i.freight_value > 1000 THEN 'freight > R$1,000 (suspect)' ELSE 'other rows' END AS grp,
       COUNT(*) AS items, ROUND(SUM(i.freight_value), 0) AS freight, ROUND(SUM(i.price), 0) AS item_price,
       ROUND(100.0 * SUM(i.freight_value) / SUM(i.price), 1) AS freight_pct_of_price
FROM items i JOIN orders o USING (order_id)
WHERE o.order_status NOT IN ('canceled', 'unavailable')
  AND o.order_purchase_timestamp >= '2018-06-01' AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY grp ORDER BY grp;
