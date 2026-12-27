-- Finding 2: where lateness sits (customer state, and seller-to-customer lane)
SELECT c.customer_state, COUNT(*) AS delivered_orders,
       ROUND(AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1.0 ELSE 0 END) * 100, 1) AS late_pct
FROM orders o JOIN customers c USING(customer_id)
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1 ORDER BY late_pct DESC LIMIT 5;
-- Lanes: SP sellers to RJ customers vs SP to SP vs SP to other states
SELECT CASE WHEN c.customer_state = 'RJ' THEN 'SP seller -> RJ customer'
            WHEN c.customer_state = 'SP' THEN 'SP seller -> SP customer'
            ELSE 'SP seller -> other' END AS lane,
       COUNT(*) AS n,
       ROUND(AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1.0 ELSE 0 END) * 100, 1) AS late_pct,
       ROUND(AVG(date_diff('day', o.order_purchase_timestamp, o.order_delivered_customer_date)), 1) AS avg_days_to_deliver
FROM orders o JOIN customers c USING(customer_id) JOIN items i USING(order_id) JOIN sellers s USING(seller_id)
WHERE s.seller_state = 'SP' AND o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1 ORDER BY 1;
-- RJ customers by seller state (shows RJ is late regardless of origin)
SELECT s.seller_state, COUNT(*) AS n,
       ROUND(AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1.0 ELSE 0 END) * 100, 1) AS late_pct
FROM orders o JOIN customers c USING(customer_id) JOIN items i USING(order_id) JOIN sellers s USING(seller_id)
WHERE c.customer_state = 'RJ' AND o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1 HAVING COUNT(*) >= 1000 ORDER BY 2 DESC;
