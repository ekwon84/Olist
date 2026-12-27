-- Finding 4: freight is a much larger share of the price for buyers far from sellers.
-- Unit: one row = one item (order_id, order_item_id), de-duplicated (items has exact duplicate rows).
-- Freight-to-price = sum(freight_value) / sum(price) for the items in the group.
-- Window: Jan 2017 - Aug 2018, EXCLUDING Jun-Aug 2018, when freight values are corrupted (see finding5.sql).
-- Customer state = where the goods were delivered. Seller state = where they shipped from.
-- Part A: by customer state
WITH d AS (SELECT DISTINCT * FROM items),
j AS (
  SELECT c.customer_state AS st, d.price, d.freight_value
  FROM d JOIN orders o USING(order_id) JOIN customers c USING(customer_id)
  WHERE o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-09-01'
    AND NOT (o.order_purchase_timestamp >= '2018-06-01' AND o.order_purchase_timestamp < '2018-09-01')
)
SELECT st, COUNT(*) AS items, ROUND(SUM(price),0) AS item_value,
  ROUND(SUM(freight_value)/SUM(price),3) AS freight_to_price,
  ROUND(AVG(freight_value),2) AS avg_freight
FROM j GROUP BY 1 HAVING COUNT(*) >= 300 ORDER BY 4 DESC;

-- Part B: same state vs different state
WITH d AS (SELECT DISTINCT * FROM items)
SELECT (s.seller_state = c.customer_state) AS same_state, COUNT(*) AS items,
  ROUND(100.0*COUNT(*)/(SELECT COUNT(*) FROM d JOIN orders o2 USING(order_id) WHERE o2.order_purchase_timestamp >= '2017-01-01' AND o2.order_purchase_timestamp < '2018-09-01' AND NOT (o2.order_purchase_timestamp >= '2018-06-01' AND o2.order_purchase_timestamp < '2018-09-01')),2) AS pct_items,
  ROUND(SUM(d.freight_value)/SUM(d.price),3) AS freight_to_price
FROM d JOIN orders o USING(order_id) JOIN customers c USING(customer_id) JOIN sellers s USING(seller_id)
WHERE o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-09-01'
  AND NOT (o.order_purchase_timestamp >= '2018-06-01' AND o.order_purchase_timestamp < '2018-09-01')
GROUP BY 1 ORDER BY 1;
