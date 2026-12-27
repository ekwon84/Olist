-- Finding 4: revenue concentration by seller state
SELECT s.seller_state, ROUND(SUM(i.price), 0) AS item_revenue,
       ROUND(SUM(i.price) * 100.0 / (SELECT SUM(price) FROM items), 1) AS pct_of_revenue
FROM items i JOIN sellers s USING(seller_id)
GROUP BY 1 ORDER BY 2 DESC LIMIT 5;
-- Top 10% of sellers share of item revenue
WITH s AS (SELECT seller_id, SUM(price) AS gmv FROM items GROUP BY 1),
     r AS (SELECT gmv, ROW_NUMBER() OVER (ORDER BY gmv DESC) AS rn, COUNT(*) OVER () AS n FROM s)
SELECT COUNT(*) AS sellers,
       ROUND(SUM(CASE WHEN rn <= n * 0.1 THEN gmv END) * 100.0 / SUM(gmv), 1) AS top10pct_share
FROM r;
