-- Finding 4: two recording problems in items distort 2018 reporting.
-- (a) Exact duplicate item rows, all in 2018-05.
-- (b) Freight on items from SC-state sellers, 2018-06 to 2018-08, is about 100 times normal.
--     Flag rule: seller_state = 'SC', order placed 2018-06-01 to 2018-08-31, freight_value > 500.
--     Check: no non-SC item in that window exceeds R$375 and no item before June 2018 exceeds R$410.
-- Payment check: payments should equal price + freight if the freight was charged to the customer.

-- 4a. Raw item rows vs distinct item rows by month
WITH raw AS (SELECT o.order_purchase_timestamp AS ts, i.* FROM orders o JOIN items i USING (order_id))
SELECT strftime(ts, '%Y-%m') AS ym,
       COUNT(*) AS raw_item_rows,
       (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM raw r2 WHERE strftime(r2.ts, '%Y-%m') = strftime(raw.ts, '%Y-%m'))) AS distinct_item_rows,
       COUNT(*) - (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM raw r2 WHERE strftime(r2.ts, '%Y-%m') = strftime(raw.ts, '%Y-%m'))) AS duplicate_rows
FROM raw WHERE ts >= '2018-03-01' AND ts < '2018-10-01' GROUP BY 1 ORDER BY 1;

-- 4b. Price GMV in May 2018, raw vs deduplicated (non-canceled orders)
SELECT 'raw' AS version, ROUND(SUM(i.price), 0) AS item_gmv_brl
FROM orders o JOIN items i USING (order_id)
WHERE o.order_status NOT IN ('canceled', 'unavailable') AND strftime(o.order_purchase_timestamp, '%Y-%m') = '2018-05'
UNION ALL
SELECT 'deduplicated', ROUND(SUM(i.price), 0)
FROM orders o JOIN (SELECT DISTINCT * FROM items) i USING (order_id)
WHERE o.order_status NOT IN ('canceled', 'unavailable') AND strftime(o.order_purchase_timestamp, '%Y-%m') = '2018-05';

-- 4c. Median and mean freight per item by month: SC sellers vs all other sellers (distinct items, Mar-Oct 2018)
WITH it AS (SELECT DISTINCT * FROM items)
SELECT strftime(o.order_purchase_timestamp, '%Y-%m') AS ym,
       CASE WHEN s.seller_state = 'SC' THEN 'SC seller' ELSE 'other seller' END AS seller_group,
       COUNT(*) AS items,
       ROUND(MEDIAN(it.freight_value), 2) AS median_freight_brl,
       ROUND(AVG(it.freight_value), 2) AS mean_freight_brl
FROM orders o JOIN it USING (order_id) JOIN sellers s USING (seller_id)
WHERE o.order_purchase_timestamp >= '2018-03-01' AND o.order_purchase_timestamp < '2018-10-01'
GROUP BY 1, 2 ORDER BY 1, 2;

-- 4d. Flagged items: size of the problem and payment reconciliation at order level
WITH it AS (SELECT DISTINCT * FROM items),
flag AS (SELECT it.order_id, it.order_item_id, it.freight_value
         FROM it JOIN orders o USING (order_id) JOIN sellers s USING (seller_id)
         WHERE s.seller_state = 'SC' AND o.order_purchase_timestamp >= '2018-06-01' AND o.order_purchase_timestamp < '2018-09-01'
           AND it.freight_value > 500),
ord AS (SELECT o.order_id, SUM(it.price) AS price, SUM(it.freight_value) AS freight,
               MAX(CASE WHEN f.order_id IS NOT NULL THEN 1 ELSE 0 END) AS flagged
        FROM orders o JOIN it USING (order_id) LEFT JOIN flag f ON f.order_id = o.order_id AND f.order_item_id = it.order_item_id
        WHERE o.order_purchase_timestamp >= '2018-06-01' AND o.order_purchase_timestamp < '2018-09-01'
        GROUP BY 1),
pay AS (SELECT order_id, SUM(payment_value) AS paid FROM payments GROUP BY 1)
SELECT ord.flagged AS flagged_order,
       COUNT(*) AS orders,
       ROUND(SUM(freight), 0) AS recorded_freight_brl,
       ROUND(AVG(paid - price), 2) AS avg_paid_minus_item_price_brl,
       ROUND(AVG(freight), 2) AS avg_recorded_freight_brl,
       ROUND(100.0 * AVG(CASE WHEN ABS(paid - (price + freight)) < 0.5 THEN 1 ELSE 0 END), 1) AS pct_paid_equals_price_plus_freight
FROM ord JOIN pay USING (order_id) GROUP BY 1 ORDER BY 1;

-- 4e. Number of flagged item rows and orders
SELECT COUNT(*) AS flagged_item_rows, COUNT(DISTINCT i.order_id) AS flagged_orders, ROUND(SUM(i.freight_value), 0) AS flagged_freight_brl
FROM (SELECT DISTINCT * FROM items) i JOIN sellers s USING (seller_id) JOIN orders o USING (order_id)
WHERE s.seller_state = 'SC' AND o.order_purchase_timestamp >= '2018-06-01' AND o.order_purchase_timestamp < '2018-09-01'
  AND i.freight_value > 500;
