-- Finding 1: late deliveries drive low reviews, concentrated on the SP-seller to RJ-customer lane.
-- Row = delivered order (orders.order_status = 'delivered' with a delivered date).
-- Late = delivered after the estimated delivery date. Review = average review_score per order.
-- Dedupe items with DISTINCT before joining (7,925 exact duplicate rows exist in May 2018).

-- 1a. Review score by delivery outcome
WITH r AS (SELECT order_id, AVG(review_score) s FROM reviews GROUP BY 1),
d AS (SELECT o.order_id, o.order_delivered_customer_date > o.order_estimated_delivery_date AS late,
             DATE_DIFF('day', o.order_estimated_delivery_date, o.order_delivered_customer_date) AS days_late
      FROM orders o WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL)
SELECT CASE WHEN NOT d.late THEN 'on time'
            WHEN d.days_late <= 7 THEN 'late 1-7 days'
            WHEN d.days_late <= 14 THEN 'late 8-14 days'
            ELSE 'late 15+ days' END AS delivery_outcome,
       COUNT(*) AS orders_with_review_base,
       COUNT(r.s) AS orders_with_review,
       ROUND(AVG(r.s), 2) AS avg_review_score,
       ROUND(100.0 * AVG(CASE WHEN r.s <= 2 THEN 1 ELSE 0 END), 1) AS pct_1_or_2_stars
FROM d LEFT JOIN r USING (order_id)
GROUP BY 1 ORDER BY 1;

-- 1b. Late share overall and by customer state (top 8 by delivered orders)
SELECT c.customer_state,
       COUNT(*) AS delivered_orders,
       SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END) AS late_orders,
       ROUND(100.0 * AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END), 1) AS late_pct
FROM orders o JOIN customers c USING (customer_id)
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1 ORDER BY delivered_orders DESC LIMIT 8;

-- 1c. Lane view: seller state x customer state (order level, dedupe items)
WITH it AS (SELECT DISTINCT * FROM items),
x AS (SELECT o.order_id, c.customer_state AS cst, MAX(s.seller_state) AS sst,
             (o.order_delivered_customer_date > o.order_estimated_delivery_date) AS late
      FROM orders o JOIN customers c USING (customer_id) JOIN it USING (order_id) JOIN sellers s USING (seller_id)
      WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
      GROUP BY 1, 2, 4)
SELECT CASE WHEN cst = 'RJ' THEN 'RJ customer' ELSE 'other customer' END AS customer_group,
       CASE WHEN sst = 'SP' THEN 'SP seller' ELSE 'other seller' END AS seller_group,
       COUNT(*) AS orders,
       SUM(CASE WHEN late THEN 1 ELSE 0 END) AS late_orders,
       ROUND(100.0 * AVG(CASE WHEN late THEN 1 ELSE 0 END), 1) AS late_pct
FROM x GROUP BY 1, 2 ORDER BY 1, 2;

-- 1d. Late share for RJ customers by month of purchase (shows the Dec 2017 to Mar 2018 peak)
SELECT strftime(o.order_purchase_timestamp, '%Y-%m') AS ym, COUNT(*) AS delivered_orders,
       ROUND(100.0 * AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END), 1) AS late_pct
FROM orders o JOIN customers c USING (customer_id)
WHERE c.customer_state = 'RJ' AND o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2017-11-01' AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY 1 ORDER BY 1;
