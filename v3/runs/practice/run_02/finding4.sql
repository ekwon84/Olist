-- Finding 4: freight is a heavy burden in far Northern and Northeastern states
-- Freight rows with freight_value >= 1000 BRL are treated as data errors and excluded (see other.sql)
WITH it AS (SELECT DISTINCT * FROM items WHERE freight_value < 1000)
SELECT c.customer_state AS state,
       COUNT(DISTINCT it.order_id) AS orders,
       ROUND(AVG(it.price), 2) AS avg_item_price_brl,
       ROUND(AVG(it.freight_value), 2) AS avg_freight_brl,
       ROUND(100.0 * SUM(it.freight_value) / SUM(it.price), 1) AS freight_pct_of_price
FROM it JOIN orders o USING (order_id) JOIN customers c USING (customer_id)
GROUP BY 1 HAVING COUNT(DISTINCT it.order_id) >= 300
ORDER BY freight_pct_of_price DESC;

-- overall freight ratio (clean rows) and SP reference
WITH it AS (SELECT DISTINCT * FROM items WHERE freight_value < 1000)
SELECT ROUND(100.0 * SUM(freight_value) / SUM(price), 1) AS freight_pct_all_clean,
       ROUND(AVG(freight_value), 2) AS avg_freight_all_clean
FROM it;
