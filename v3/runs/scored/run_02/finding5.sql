-- Finding 5: revenue depends heavily on a small group of sellers
-- Scope: items in orders purchased 2017-01-01 to 2018-08-31, status not canceled/unavailable.
-- Revenue = item price (excluding freight). Duplicate item rows removed with DISTINCT (see other.sql).
-- Query A: revenue by seller decile (decile 1 = top 10% of sellers)
WITH it AS (SELECT DISTINCT * FROM items),
o AS (SELECT * FROM orders WHERE order_purchase_timestamp >= '2017-01-01' AND order_purchase_timestamp < '2018-09-01'
      AND order_status NOT IN ('canceled', 'unavailable')),
s AS (SELECT it.seller_id, SUM(it.price) rev FROM o JOIN it USING (order_id) GROUP BY 1),
d AS (SELECT seller_id, rev, NTILE(10) OVER (ORDER BY rev DESC) decile FROM s)
SELECT decile, COUNT(*) sellers, ROUND(SUM(rev), 0) revenue,
  ROUND(100.0 * SUM(rev) / SUM(SUM(rev)) OVER (), 1) share_pct
FROM d GROUP BY 1 ORDER BY 1;

-- Query B: how many sellers make up 80% of revenue, and total seller count
WITH it AS (SELECT DISTINCT * FROM items),
o AS (SELECT * FROM orders WHERE order_purchase_timestamp >= '2017-01-01' AND order_purchase_timestamp < '2018-09-01'
      AND order_status NOT IN ('canceled', 'unavailable')),
s AS (SELECT it.seller_id, SUM(it.price) rev FROM o JOIN it USING (order_id) GROUP BY 1),
c AS (SELECT rev, SUM(rev) OVER (ORDER BY rev DESC) cum, SUM(rev) OVER () total, ROW_NUMBER() OVER (ORDER BY rev DESC) rn FROM s)
SELECT (SELECT COUNT(*) FROM s) sellers_with_sales,
  MIN(rn) FILTER (WHERE cum >= 0.8 * total) sellers_for_80pct,
  ROUND(100.0 * MIN(rn) FILTER (WHERE cum >= 0.8 * total) / (SELECT COUNT(*) FROM s), 1) pct_of_sellers_for_80pct
FROM c;

-- Query C: top-decile sellers by year (share of that year's revenue)
WITH it AS (SELECT DISTINCT * FROM items),
o AS (SELECT *, strftime(order_purchase_timestamp, '%Y') yr FROM orders WHERE order_purchase_timestamp >= '2017-01-01' AND order_purchase_timestamp < '2018-09-01'
      AND order_status NOT IN ('canceled', 'unavailable')),
sy AS (SELECT o.yr, it.seller_id, SUM(it.price) rev FROM o JOIN it USING (order_id) GROUP BY 1, 2),
top AS (SELECT yr, seller_id, rev, NTILE(10) OVER (PARTITION BY yr ORDER BY rev DESC) decile FROM sy)
SELECT yr, ROUND(100.0 * SUM(CASE WHEN decile = 1 THEN rev ELSE 0 END) / SUM(rev), 1) top_decile_share_pct,
  COUNT(*) sellers
FROM top GROUP BY 1 ORDER BY 1;

-- Query D: total item revenue in scope (denominator for the shares above)
WITH it AS (SELECT DISTINCT * FROM items)
SELECT COUNT(DISTINCT o.order_id) orders, ROUND(SUM(it.price), 0) item_revenue
FROM orders o JOIN it USING (order_id)
WHERE o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-09-01'
  AND o.order_status NOT IN ('canceled', 'unavailable');
