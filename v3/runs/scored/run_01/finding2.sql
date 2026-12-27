-- Finding 2: Rio de Janeiro customers wait far longer on the carrier leg and are late far more often
SELECT CASE WHEN c.customer_state='RJ' THEN 'RJ' ELSE 'all other states' END grp,
       COUNT(*) orders,
       ROUND(AVG(CASE WHEN o.order_delivered_customer_date>o.order_estimated_delivery_date THEN 1.0 ELSE 0 END),3) late_rate,
       ROUND(AVG(DATEDIFF('day',o.order_delivered_carrier_date,o.order_delivered_customer_date)),1) carrier_to_customer_days,
       ROUND(AVG(DATEDIFF('day',o.order_purchase_timestamp,o.order_delivered_carrier_date)),1) seller_handover_days,
       ROUND(AVG(DATEDIFF('day',o.order_purchase_timestamp,o.order_estimated_delivery_date)),1) promised_days
FROM orders o JOIN customers c USING(customer_id)
WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL AND o.order_delivered_carrier_date IS NOT NULL
GROUP BY 1 ORDER BY 1;
-- RJ late rate by seller state (shows the problem is not one seller region)
WITH os AS (SELECT DISTINCT i.order_id, s.seller_state ss FROM items i JOIN sellers s USING(seller_id))
SELECT os.ss seller_state, COUNT(*) orders,
       ROUND(AVG(CASE WHEN o.order_delivered_customer_date>o.order_estimated_delivery_date THEN 1.0 ELSE 0 END),3) late_rate
FROM orders o JOIN customers c USING(customer_id) JOIN os USING(order_id)
WHERE c.customer_state='RJ' AND o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1 HAVING COUNT(*)>=200 ORDER BY 2 DESC;
