-- Finding 5: freight is heavy on low-value items; revenue concentrates in a few categories
-- (a) freight as a share of price by item price band
SELECT CASE WHEN price<20 THEN 'a under 20'
            WHEN price<50 THEN 'b 20-49'
            WHEN price<100 THEN 'c 50-99'
            WHEN price<200 THEN 'd 100-199'
            ELSE 'e 200 and over' END price_band,
       COUNT(*) items,
       ROUND(AVG(price),2) avg_price,
       ROUND(AVG(freight_value),2) avg_freight,
       ROUND(SUM(freight_value)/SUM(price),3) freight_to_price,
       ROUND(AVG(CASE WHEN freight_value>price THEN 1.0 ELSE 0 END),3) share_freight_above_price
FROM items GROUP BY 1 ORDER BY 1;
-- (b) category revenue share, top categories
WITH x AS (
  SELECT COALESCE(c.product_category_name_english,'unknown') cat, SUM(i.price) rev
  FROM items i JOIN products p USING(product_id) LEFT JOIN categories c USING(product_category_name)
  GROUP BY 1)
SELECT cat, ROUND(rev,0) revenue, ROUND(rev/(SELECT SUM(price) FROM items),3) share
FROM x ORDER BY rev DESC LIMIT 10;
