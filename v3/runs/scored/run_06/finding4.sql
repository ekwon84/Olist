-- Finding 4: the Southeast carries most revenue; the North and Northeast wait longer and pay more freight.
-- Unit: order item, dedup with DISTINCT. Valid orders (not canceled/unavailable), purchases 2017-01 to 2018-08.
-- Freight averages exclude item rows with freight above R$1,000 (the June-August 2018 outliers in finding 2).
-- Customer state is used for location. Days to deliver = delivered date minus purchase date, delivered orders only.
-- 4a: by customer state
WITH it AS (SELECT DISTINCT * FROM items),
o AS (SELECT * FROM orders WHERE order_status NOT IN ('canceled','unavailable')
      AND order_purchase_timestamp>='2017-01-01' AND order_purchase_timestamp<'2018-09-01')
SELECT c.customer_state st, COUNT(DISTINCT o.order_id) orders, ROUND(SUM(it.price),0) item_rev,
  ROUND(100.0*SUM(it.price)/(SELECT SUM(price) FROM it JOIN o USING(order_id)),1) pct_rev,
  ROUND(AVG(CASE WHEN o.order_delivered_customer_date IS NOT NULL THEN date_diff('day', o.order_purchase_timestamp, o.order_delivered_customer_date) END),1) avg_days_to_deliver,
  ROUND(AVG(CASE WHEN it.freight_value<=1000 THEN it.freight_value END),2) avg_freight
FROM o JOIN it USING(order_id) JOIN customers c USING(customer_id)
GROUP BY 1 ORDER BY item_rev DESC;

-- 4b: regional groups (SE = SP, RJ, MG, ES; North = N states; Northeast = NE states; South = S states; Center-West = CO states)
WITH it AS (SELECT DISTINCT * FROM items),
o AS (SELECT * FROM orders WHERE order_status NOT IN ('canceled','unavailable')
      AND order_purchase_timestamp>='2017-01-01' AND order_purchase_timestamp<'2018-09-01'),
g AS (SELECT o.order_id, o.order_delivered_customer_date dl, o.order_purchase_timestamp p, c.customer_state st FROM o JOIN customers c USING(customer_id))
SELECT CASE WHEN st IN ('SP','RJ','MG','ES') THEN 'Southeast' WHEN st IN ('PR','SC','RS') THEN 'South'
            WHEN st IN ('MT','MS','GO','DF') THEN 'Center-West' WHEN st IN ('AC','AP','AM','PA','RO','RR','TO') THEN 'North'
            ELSE 'Northeast' END region,
  COUNT(DISTINCT g.order_id) orders, ROUND(SUM(it.price),0) item_rev,
  ROUND(AVG(CASE WHEN dl IS NOT NULL THEN date_diff('day', p, dl) END),1) avg_days_to_deliver,
  ROUND(AVG(CASE WHEN it.freight_value<=1000 THEN it.freight_value END),2) avg_freight, ROUND(AVG(CASE WHEN it.freight_value<=1000 THEN it.freight_value/it.price END),3) freight_to_price
FROM g JOIN it USING(order_id) GROUP BY 1 ORDER BY item_rev DESC;

-- 4c: late share of delivered orders by customer state, top 10 by late share (min 300 orders)
WITH d AS (SELECT c.customer_state st, CASE WHEN o.order_delivered_customer_date>o.order_estimated_delivery_date THEN 1.0 ELSE 0 END late
  FROM orders o JOIN customers c USING(customer_id) WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL)
SELECT st, COUNT(*) orders, ROUND(AVG(late),3) late_share FROM d GROUP BY 1 HAVING COUNT(*)>=300 ORDER BY late_share DESC LIMIT 10;

-- 4d: sellers and item revenue by seller state (valid orders 2017-01 to 2018-08, dedup items)
-- O10: sellers and item revenue by seller state (valid orders 2017-01 to 2018-08, dedup items)
WITH it AS (SELECT DISTINCT * FROM items),
o AS (SELECT * FROM orders WHERE order_status NOT IN ('canceled','unavailable') AND order_purchase_timestamp>='2017-01-01' AND order_purchase_timestamp<'2018-09-01')
SELECT sl.seller_state, COUNT(DISTINCT it.seller_id) sellers, ROUND(SUM(it.price),0) item_rev,
  ROUND(100.0*SUM(it.price)/(SELECT SUM(price) FROM it JOIN o USING(order_id)),1) pct_rev
FROM it JOIN o USING(order_id) JOIN sellers sl USING(seller_id) GROUP BY 1 ORDER BY item_rev DESC LIMIT 8;
