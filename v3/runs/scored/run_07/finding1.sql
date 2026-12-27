-- Finding 1: late delivery vs review score (delivered orders with a review)
WITH d AS (
 SELECT o.order_id,
        o.order_delivered_customer_date > o.order_estimated_delivery_date AS is_late,
        r.review_score AS s
 FROM orders o JOIN reviews r USING(order_id)
 WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL)
SELECT CASE WHEN is_late THEN 'late' ELSE 'on time' END AS timing,
       COUNT(*) AS reviewed_orders,
       ROUND(AVG(s), 2) AS avg_score,
       ROUND(AVG(CASE WHEN s <= 2 THEN 1.0 ELSE 0 END) * 100, 1) AS pct_1_2_star
FROM d GROUP BY 1;
-- Late share of all delivered orders
SELECT COUNT(*) AS delivered_orders,
       SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) AS late_orders,
       ROUND(AVG(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1.0 ELSE 0 END) * 100, 1) AS late_pct
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL;
