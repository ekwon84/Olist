-- Finding 5: item sales are concentrated in a small share of sellers.
-- Row = seller. GMV = sum of deduplicated item prices (R$, excludes freight) on orders not canceled or unavailable.
-- Whole window (2016-09 to 2018-10). Sellers ranked by GMV; shares are of total GMV.

-- 5a. Concentration summary
WITH it AS (SELECT DISTINCT * FROM items),
g AS (SELECT it.seller_id, SUM(it.price) AS gmv FROM it JOIN orders o USING (order_id)
      WHERE o.order_status NOT IN ('canceled', 'unavailable') GROUP BY 1),
r AS (SELECT seller_id, gmv, ROW_NUMBER() OVER (ORDER BY gmv DESC) AS rk, COUNT(*) OVER () AS n, SUM(gmv) OVER () AS tot FROM g)
SELECT COUNT(*) AS sellers_with_sales,
       ROUND(MAX(tot), 0) AS total_item_gmv_brl,
       ROUND(100 * SUM(CASE WHEN rk <= 0.01 * n THEN gmv ELSE 0 END) / MAX(tot), 1) AS top1pct_sellers_share_pct,
       ROUND(100 * SUM(CASE WHEN rk <= 0.10 * n THEN gmv ELSE 0 END) / MAX(tot), 1) AS top10pct_sellers_share_pct,
       ROUND(100 * SUM(CASE WHEN rk <= 0.50 * n THEN gmv ELSE 0 END) / MAX(tot), 1) AS top50pct_sellers_share_pct,
       ROUND(100 * SUM(CASE WHEN rk <= 10 THEN gmv ELSE 0 END) / MAX(tot), 1) AS top10_sellers_share_pct
FROM r;

-- 5b. Top 10 sellers by GMV
WITH it AS (SELECT DISTINCT * FROM items),
g AS (SELECT it.seller_id, SUM(it.price) AS gmv, COUNT(DISTINCT it.order_id) AS orders FROM it JOIN orders o USING (order_id)
      WHERE o.order_status NOT IN ('canceled', 'unavailable') GROUP BY 1)
SELECT g.seller_id, s.seller_state, g.orders, ROUND(g.gmv, 0) AS gmv_brl
FROM g JOIN sellers s USING (seller_id)
ORDER BY g.gmv DESC LIMIT 10;
