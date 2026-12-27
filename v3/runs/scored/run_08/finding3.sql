-- Finding 3: delivery gap by customer region
-- Row = delivered order with a delivered date, joined to the customer's state.
-- Region mapping: standard Brazilian macro-regions.
-- Review score per order = average review_score (reviewed orders only).
WITH r AS (SELECT order_id, avg(review_score) AS score FROM reviews GROUP BY 1),
base AS (
  SELECT c.customer_state AS st,
         CASE WHEN c.customer_state IN ('AC','AP','AM','PA','RO','RR','TO') THEN 'North'
              WHEN c.customer_state IN ('AL','BA','CE','MA','PB','PE','PI','RN','SE') THEN 'Northeast'
              WHEN c.customer_state IN ('DF','GO','MT','MS') THEN 'Center-West'
              WHEN c.customer_state IN ('ES','MG','RJ','SP') THEN 'Southeast'
              WHEN c.customer_state IN ('PR','RS','SC') THEN 'South' END AS region,
         o.order_purchase_timestamp AS purchased,
         o.order_delivered_customer_date AS delivered_at,
         o.order_estimated_delivery_date AS est,
         r.score
  FROM orders o
  JOIN customers c USING (customer_id)
  LEFT JOIN r USING (order_id)
  WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
)
-- Region summary
SELECT region,
       count(*) AS delivered_orders,
       round(avg(date_diff('day', purchased, delivered_at)),1) AS avg_days_to_deliver,
       round(100.0*avg(CASE WHEN delivered_at > est THEN 1 ELSE 0 END),1) AS late_pct,
       round(avg(score),2) AS avg_review
FROM base GROUP BY 1 ORDER BY avg_days_to_deliver DESC;

-- State detail (states with at least 200 delivered orders)
WITH r AS (SELECT order_id, avg(review_score) AS score FROM reviews GROUP BY 1)
SELECT c.customer_state AS st,
       count(*) AS delivered_orders,
       round(avg(date_diff('day', o.order_purchase_timestamp, o.order_delivered_customer_date)),1) AS avg_days_to_deliver,
       round(100.0*avg(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END),1) AS late_pct,
       round(avg(r.score),2) AS avg_review
FROM orders o JOIN customers c USING (customer_id) LEFT JOIN r USING (order_id)
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1 HAVING count(*) >= 200 ORDER BY avg_days_to_deliver DESC;

-- Late share by customer state and purchase half-year, to see whether the gap is structural or a period effect
WITH r AS (SELECT order_id FROM reviews GROUP BY 1)
SELECT c.customer_state AS st,
       CASE WHEN o.order_purchase_timestamp < '2017-07-01' THEN 'H1 2017 (Jan-Jun)'
            WHEN o.order_purchase_timestamp < '2018-01-01' THEN 'H2 2017 (Jul-Dec)'
            ELSE '2018 (Jan-Aug)' END AS period,
       count(*) AS delivered,
       round(100.0*avg(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END),1) AS late_pct
FROM orders o JOIN customers c USING (customer_id)
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
  AND c.customer_state IN ('SP','RJ','MG','BA','CE','MA','AL')
  AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY 1,2 ORDER BY 1,2;

-- Share of all late deliveries and of all delivered orders, by customer state (top states)
WITH d AS (
  SELECT c.customer_state AS st, (o.order_delivered_customer_date > o.order_estimated_delivery_date) AS is_late
  FROM orders o JOIN customers c USING (customer_id)
  WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
)
SELECT CASE WHEN st IN ('RJ','SP','MG') THEN st ELSE 'other states' END AS st_group,
       count(*) AS delivered,
       round(100.0*count(*)/sum(count(*)) OVER (),1) AS share_of_delivered_pct,
       sum(CASE WHEN is_late THEN 1 ELSE 0 END) AS late_orders,
       round(100.0*sum(CASE WHEN is_late THEN 1 ELSE 0 END)/sum(sum(CASE WHEN is_late THEN 1 ELSE 0 END)) OVER (),1) AS share_of_late_pct
FROM d GROUP BY 1 ORDER BY 1;

-- Late rate by calendar year of purchase (delivered orders)
SELECT strftime(order_purchase_timestamp,'%Y') AS yr,
       count(*) AS delivered,
       round(100.0*avg(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END),1) AS late_pct
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
  AND order_purchase_timestamp < '2018-09-01'
GROUP BY 1 ORDER BY 1;

-- RJ customers: late rate by the seller's state (is it the seller's location or the destination?)
WITH it AS (SELECT DISTINCT order_id, seller_id FROM items)
SELECT s.seller_state AS seller_state,
       count(DISTINCT o.order_id) AS rj_customer_orders,
       round(100.0*avg(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END),1) AS late_pct
FROM orders o
JOIN customers c USING (customer_id)
JOIN it USING (order_id)
JOIN sellers s USING (seller_id)
WHERE c.customer_state = 'RJ'
  AND o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1 HAVING count(DISTINCT o.order_id) > 100 ORDER BY rj_customer_orders DESC;
