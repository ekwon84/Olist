-- Finding 3: freight burden on low-price bulky categories
SELECT COALESCE(cat.product_category_name_english, 'unknown') AS category,
       COUNT(*) AS items,
       ROUND(AVG(i.price), 2) AS avg_price,
       ROUND(AVG(i.freight_value), 2) AS avg_freight,
       ROUND(SUM(i.freight_value) / SUM(i.price), 2) AS freight_to_price
FROM items i
LEFT JOIN products p USING (product_id)
LEFT JOIN categories cat ON cat.product_category_name = p.product_category_name
GROUP BY 1
HAVING COUNT(*) >= 3000
ORDER BY freight_to_price DESC
LIMIT 10;

-- Overall freight share and the freight-to-price ratio for orders under R$50 of goods
SELECT ROUND(SUM(freight_value) / SUM(price), 3) AS overall_freight_to_price,
       ROUND(100.0 * SUM(freight_value) / SUM(price + freight_value), 1) AS freight_share_of_bill_pct
FROM items;

-- Average review score by category (order-level averages), for categories with 500+ orders
WITH r AS (SELECT order_id, AVG(review_score) AS sc FROM reviews GROUP BY order_id)
SELECT COALESCE(cat.product_category_name_english, 'unknown') AS category,
       COUNT(DISTINCT i.order_id) AS orders,
       ROUND(AVG(r.sc), 2) AS avg_review_score
FROM items i
LEFT JOIN r USING (order_id)
LEFT JOIN products p USING (product_id)
LEFT JOIN categories cat ON cat.product_category_name = p.product_category_name
GROUP BY 1
HAVING COUNT(DISTINCT i.order_id) >= 500
ORDER BY avg_review_score ASC
LIMIT 10;

-- Overall average review score (order-level) for comparison
SELECT ROUND(AVG(sc), 2) AS overall_avg_review_score
FROM (SELECT order_id, AVG(review_score) AS sc FROM reviews GROUP BY order_id);

-- Does a high freight-to-price ratio go with lower review scores? (order level, single-item orders for a clean ratio)
WITH one AS (
  SELECT i.order_id, i.price, i.freight_value FROM items i
  WHERE i.order_id IN (SELECT order_id FROM items GROUP BY order_id HAVING COUNT(*) = 1)),
r AS (SELECT order_id, AVG(review_score) AS sc FROM reviews GROUP BY order_id)
SELECT CASE WHEN one.freight_value / one.price < 0.2 THEN 'a: under 20%'
            WHEN one.freight_value / one.price < 0.5 THEN 'b: 20-50%'
            WHEN one.freight_value / one.price < 1.0 THEN 'c: 50-100%'
            ELSE 'd: 100%+' END AS freight_to_price_band,
       COUNT(*) AS orders,
       ROUND(AVG(r.sc), 2) AS avg_review_score
FROM one JOIN r USING (order_id)
GROUP BY 1 ORDER BY 1;
