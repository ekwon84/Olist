-- Finding 3: freight is a large share of the basket on low-priced items.
-- Unit: order item. Duplicate item rows removed with SELECT DISTINCT (exact duplicates, see other.sql).
-- Freight above R$500 is excluded: these values are implausible for a single item (see other.sql);
-- the excluded rows are counted in the second query.
WITH it AS (SELECT DISTINCT * FROM items),
clean AS (SELECT * FROM it WHERE freight_value <= 500),
banded AS (
  SELECT CASE WHEN price < 50 THEN '1. under R$50'
              WHEN price < 100 THEN '2. R$50-99'
              WHEN price < 200 THEN '3. R$100-199'
              ELSE '4. R$200+' END AS price_band,
         price, freight_value
  FROM clean
)
SELECT price_band,
       COUNT(*) AS items,
       ROUND(SUM(price), 0) AS item_value_rs,
       ROUND(SUM(freight_value), 0) AS freight_rs,
       ROUND(100.0 * SUM(freight_value) / (SUM(price) + SUM(freight_value)), 1) AS freight_pct_of_total
FROM banded
GROUP BY price_band
ORDER BY price_band;

-- Excluded freight rows
SELECT COUNT(*) AS items_freight_over_500, ROUND(SUM(freight_value), 0) AS freight_rs
FROM (SELECT DISTINCT * FROM items) WHERE freight_value > 500;
