-- Other SQL: data definition, coverage and data-quality checks used to scope the five findings.

-- 1. Row counts and distinct keys per table
SELECT 'orders' t, COUNT(*) n, COUNT(DISTINCT order_id) distinct_keys FROM orders
UNION ALL SELECT 'items', COUNT(*), COUNT(DISTINCT (order_id, order_item_id)) FROM items
UNION ALL SELECT 'payments', COUNT(*), COUNT(DISTINCT (order_id, payment_sequential)) FROM payments
UNION ALL SELECT 'reviews', COUNT(*), COUNT(DISTINCT review_id) FROM reviews
UNION ALL SELECT 'customers', COUNT(*), COUNT(DISTINCT customer_unique_id) FROM customers;

-- 2. Order status counts
SELECT order_status, COUNT(*) n FROM orders GROUP BY 1 ORDER BY 2 DESC;

-- 3. Date coverage and monthly order counts (Sep and Oct 2018 are near-empty, so the scope stops at Aug 2018)
SELECT MIN(order_purchase_timestamp) first_purchase, MAX(order_purchase_timestamp) last_purchase FROM orders;
SELECT strftime(order_purchase_timestamp, '%Y-%m') ym, COUNT(*) orders
FROM orders GROUP BY 1 ORDER BY 1;

-- 4. Duplicate item rows: identical on every column
SELECT COUNT(*) total_rows, COUNT(*) - (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM items)) exact_duplicate_rows
FROM items;
SELECT strftime(o.order_purchase_timestamp, '%Y-%m') ym,
  COUNT(*) extra_rows, ROUND(SUM(i.price), 0) price_in_extra_rows
FROM (SELECT *, ROW_NUMBER() OVER (PARTITION BY order_id, order_item_id, product_id, seller_id, shipping_limit_date, price, freight_value) rn FROM items) i
JOIN orders o USING (order_id)
WHERE i.rn > 1 GROUP BY 1 ORDER BY 1;

-- 5. May 2018 totals with and without duplicate rows
SELECT 'raw' basis, ROUND(SUM(i.price), 0) item_revenue, COUNT(*) item_rows
FROM orders o JOIN items i USING (order_id)
WHERE strftime(o.order_purchase_timestamp, '%Y-%m') = '2018-05' AND o.order_status NOT IN ('canceled', 'unavailable')
UNION ALL
SELECT 'deduplicated', ROUND(SUM(i.price), 0), COUNT(*)
FROM orders o JOIN (SELECT DISTINCT * FROM items) i USING (order_id)
WHERE strftime(o.order_purchase_timestamp, '%Y-%m') = '2018-05' AND o.order_status NOT IN ('canceled', 'unavailable');

-- 6. Freight anomaly: items with freight above R$500, by month
SELECT strftime(o.order_purchase_timestamp, '%Y-%m') ym, COUNT(*) n_items_over_500,
  COUNT(DISTINCT i.seller_id) sellers, ROUND(SUM(i.freight_value), 0) freight_over_500
FROM orders o JOIN (SELECT DISTINCT * FROM items) i USING (order_id)
WHERE i.freight_value > 500
GROUP BY 1 ORDER BY 1;

-- 7. Freight anomaly: Santa Catarina (SC) sellers before June 2018 vs June-August 2018
SELECT CASE WHEN o.order_purchase_timestamp < '2018-06-01' THEN 'before_jun_2018'
            WHEN o.order_purchase_timestamp < '2018-09-01' THEN 'jun_to_aug_2018' ELSE 'after' END period,
  COUNT(*) n_items, COUNT(DISTINCT i.seller_id) sellers,
  ROUND(AVG(i.freight_value), 2) avg_freight,
  ROUND(AVG(i.freight_value / i.price), 3) avg_freight_to_price,
  COUNT(*) FILTER (WHERE i.freight_value > i.price) freight_gt_price
FROM orders o JOIN (SELECT DISTINCT * FROM items) i USING (order_id) JOIN sellers s USING (seller_id)
WHERE s.seller_state = 'SC'
GROUP BY 1 ORDER BY 1;

-- 8. Freight anomaly: monthly freight ratio across all sellers (freight / price)
SELECT strftime(o.order_purchase_timestamp, '%Y-%m') ym,
  ROUND(SUM(i.freight_value) / SUM(i.price), 3) freight_to_price
FROM orders o JOIN (SELECT DISTINCT * FROM items) i USING (order_id)
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY 1 ORDER BY 1;

-- 9. Review duplicates: orders with more than one review row
SELECT (SELECT COUNT(*) FROM reviews) - (SELECT COUNT(DISTINCT review_id) FROM reviews) extra_rows_by_review_id,
  (SELECT COUNT(*) FROM reviews) - (SELECT COUNT(DISTINCT order_id) FROM reviews) extra_rows_by_order,
  COUNT(*) FILTER (WHERE n > 1) orders_with_multiple_reviews
FROM (SELECT order_id, COUNT(*) n FROM reviews GROUP BY 1);

-- 10. Orders missing items, payments or reviews
SELECT SUM(CASE WHEN order_id NOT IN (SELECT order_id FROM items) THEN 1 ELSE 0 END) no_items,
  SUM(CASE WHEN order_id NOT IN (SELECT order_id FROM payments) THEN 1 ELSE 0 END) no_payments,
  SUM(CASE WHEN order_id NOT IN (SELECT order_id FROM reviews) THEN 1 ELSE 0 END) no_reviews
FROM orders;

-- 11. Totals reconciliation: item revenue and freight by year (deduplicated, not canceled/unavailable)
SELECT strftime(o.order_purchase_timestamp, '%Y') yr, COUNT(DISTINCT o.order_id) orders,
  ROUND(SUM(i.price), 0) item_revenue, ROUND(SUM(i.freight_value), 0) freight
FROM orders o JOIN (SELECT DISTINCT * FROM items) i USING (order_id)
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY 1 ORDER BY 1;
