-- Finding 2: late delivery rate by customer state (delivered orders)
SELECT c.customer_state, COUNT(DISTINCT o.order_id) AS orders,
       ROUND(AVG(date_diff('day', o.order_purchase_timestamp, o.order_delivered_customer_date)),1) AS avg_days_to_deliver,
       ROUND(100.0*AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END),1) AS pct_late,
       ROUND(AVG(r.review_score),2) AS avg_score
FROM orders o JOIN customers c USING(customer_id) LEFT JOIN reviews r USING(order_id)
WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1 ORDER BY pct_late DESC;

-- Route check: customer state x seller state, major customer states
SELECT cu.customer_state AS cust_state, s.seller_state, COUNT(DISTINCT o.order_id) AS orders,
       ROUND(100.0*AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END),1) AS pct_late
FROM orders o JOIN customers cu USING(customer_id) JOIN items i USING(order_id) JOIN sellers s USING(seller_id)
WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL
  AND cu.customer_state IN ('RJ','SP','MG','BA')
GROUP BY 1,2 HAVING COUNT(DISTINCT o.order_id)>400 ORDER BY 1, orders DESC;

-- Late rate by purchase month (trend)
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') AS ym, COUNT(*) AS delivered,
       ROUND(100.0*AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END),1) AS pct_late
FROM orders o WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1 ORDER BY 1;
