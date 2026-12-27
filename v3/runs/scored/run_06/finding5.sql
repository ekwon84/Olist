-- Finding 5: a small group of sellers carries most item revenue.
-- Unit: seller. Item revenue = price only (freight excluded). Dedup items with DISTINCT.
-- Valid orders (not canceled/unavailable), purchases 2017-01 to 2018-08.
-- 5a: share of revenue held by the top 10% and top 1% of sellers
WITH it AS (SELECT DISTINCT * FROM items),
o AS (SELECT * FROM orders WHERE order_status NOT IN ('canceled','unavailable')
      AND order_purchase_timestamp>='2017-01-01' AND order_purchase_timestamp<'2018-09-01'),
s AS (SELECT it.seller_id, SUM(it.price) r FROM it JOIN o USING(order_id) GROUP BY 1),
ranked AS (SELECT r, ROW_NUMBER() OVER (ORDER BY r DESC) rn, COUNT(*) OVER () n FROM s)
SELECT COUNT(*) sellers_with_sales, ROUND(SUM(r),0) total_item_rev,
  ROUND(100.0*SUM(CASE WHEN rn<=CEIL(n*0.10) THEN r ELSE 0 END)/SUM(r),1) top10pct_share,
  ROUND(100.0*SUM(CASE WHEN rn<=CEIL(n*0.01) THEN r ELSE 0 END)/SUM(r),1) top1pct_share,
  ROUND(100.0*SUM(CASE WHEN rn<=CEIL(n*0.50) THEN r ELSE 0 END)/SUM(r),1) top50pct_share
FROM ranked;

-- 5b: sellers by revenue band: count and share of revenue
WITH it AS (SELECT DISTINCT * FROM items),
o AS (SELECT * FROM orders WHERE order_status NOT IN ('canceled','unavailable')
      AND order_purchase_timestamp>='2017-01-01' AND order_purchase_timestamp<'2018-09-01'),
s AS (SELECT it.seller_id, SUM(it.price) r FROM it JOIN o USING(order_id) GROUP BY 1)
SELECT CASE WHEN r>=100000 THEN '1 over 100k' WHEN r>=10000 THEN '2 10k-100k' WHEN r>=1000 THEN '3 1k-10k' ELSE '4 under 1k' END band,
  COUNT(*) sellers, ROUND(100.0*SUM(r)/(SELECT SUM(r) FROM s),1) pct_rev
FROM s GROUP BY 1 ORDER BY 1;

-- 5c: top 10 sellers by item revenue, with state and delivered share
WITH it AS (SELECT DISTINCT * FROM items),
o AS (SELECT * FROM orders WHERE order_status NOT IN ('canceled','unavailable')
      AND order_purchase_timestamp>='2017-01-01' AND order_purchase_timestamp<'2018-09-01')
SELECT it.seller_id, sl.seller_state, COUNT(*) items, ROUND(SUM(it.price),0) item_rev
FROM it JOIN o USING(order_id) JOIN sellers sl USING(seller_id)
GROUP BY 1,2 ORDER BY item_rev DESC LIMIT 10;
