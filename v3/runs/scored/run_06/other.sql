-- Other SQL run while exploring and checking the data (not a finding by itself)

-- O1: table row counts and columns
SELECT table_name, estimated_size FROM duckdb_tables() ORDER BY table_name;
SELECT table_name, column_name, data_type FROM information_schema.columns ORDER BY table_name, ordinal_position;

-- O2: order status counts and purchase date range
SELECT order_status, COUNT(*) n FROM orders GROUP BY 1 ORDER BY 2 DESC;
SELECT MIN(order_purchase_timestamp), MAX(order_purchase_timestamp) FROM orders;

-- O3: duplicate keys
SELECT 'orders dup order_id', COUNT(*) - COUNT(DISTINCT order_id) FROM orders;
SELECT 'items rows', COUNT(*) FROM items;
SELECT 'items distinct (order_id, order_item_id)', COUNT(*) FROM (SELECT DISTINCT order_id, order_item_id FROM items);
SELECT 'items keys with >1 row', COUNT(*) FROM (SELECT order_id, order_item_id FROM items GROUP BY 1,2 HAVING COUNT(*)>1);
SELECT 'items rows that are exact copies (all columns)', COUNT(*) - COUNT(DISTINCT (order_id, order_item_id, product_id, seller_id, shipping_limit_date, price, freight_value)) FROM items;
SELECT 'distinct item rows', COUNT(*) FROM (SELECT DISTINCT * FROM items);
SELECT 'orders with reviews >1', COUNT(*) FROM (SELECT order_id FROM reviews GROUP BY 1 HAVING COUNT(*)>1);

-- O4: orders without any item row, by status
SELECT o.order_status, COUNT(*) FROM orders o WHERE NOT EXISTS (SELECT 1 FROM items i WHERE i.order_id=o.order_id) GROUP BY 1;

-- O5: payment types (excluding not_defined)
SELECT payment_type, COUNT(*) n, ROUND(SUM(payment_value),0) v, ROUND(AVG(payment_installments),2) avg_inst
FROM payments GROUP BY 1 ORDER BY 3 DESC;

-- O6: monthly orders, valid-order item revenue and GMV (dedup items)
WITH it AS (SELECT DISTINCT * FROM items),
o AS (SELECT * FROM orders WHERE order_status NOT IN ('canceled','unavailable'))
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') ym, COUNT(DISTINCT o.order_id) orders,
  ROUND(SUM(it.price),0) item_rev, ROUND(SUM(it.price+it.freight_value),0) gmv
FROM o JOIN it USING(order_id) GROUP BY 1 ORDER BY 1;

-- O7: year-on-year, Jan to Aug, valid orders (dedup items)
WITH it AS (SELECT DISTINCT * FROM items),
o AS (SELECT * FROM orders WHERE order_status NOT IN ('canceled','unavailable'))
SELECT strftime(o.order_purchase_timestamp,'%Y') yr, COUNT(DISTINCT o.order_id) orders, ROUND(SUM(it.price),0) item_rev
FROM o JOIN it USING(order_id)
WHERE strftime(o.order_purchase_timestamp,'%m') BETWEEN '01' AND '08' AND o.order_purchase_timestamp>='2017-01-01' AND o.order_purchase_timestamp<'2018-09-01'
GROUP BY 1 ORDER BY 1;

-- O8: review score distribution
SELECT review_score, COUNT(*) FROM reviews GROUP BY 1 ORDER BY 1;

-- O9: top categories by item revenue, valid orders 2017-01 to 2018-08 (dedup items)
WITH it AS (SELECT DISTINCT * FROM items),
o AS (SELECT * FROM orders WHERE order_status NOT IN ('canceled','unavailable') AND order_purchase_timestamp>='2017-01-01' AND order_purchase_timestamp<'2018-09-01'),
v AS (SELECT it.*, COALESCE(c.product_category_name_english,p.product_category_name,'unknown') cat
      FROM it JOIN o USING(order_id) LEFT JOIN products p USING(product_id) LEFT JOIN categories c ON c.product_category_name=p.product_category_name)
SELECT cat, COUNT(*) items, ROUND(SUM(price),0) rev, ROUND(100.0*SUM(price)/(SELECT SUM(price) FROM v),1) pct FROM v GROUP BY 1 ORDER BY rev DESC LIMIT 10;

