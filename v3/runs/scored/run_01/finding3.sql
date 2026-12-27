-- Finding 3: late deliveries cluster in peak months and track seller handover delays
-- (a) monthly late rate and order volume
SELECT strftime(order_purchase_timestamp,'%Y-%m') order_month,
       COUNT(*) orders,
       ROUND(AVG(CASE WHEN order_delivered_customer_date>order_estimated_delivery_date THEN 1.0 ELSE 0 END),3) late_rate
FROM orders
WHERE order_status='delivered' AND order_delivered_customer_date IS NOT NULL
GROUP BY 1 ORDER BY 1;
-- (b) late rate by seller handover time (purchase to carrier pickup)
SELECT CASE WHEN DATEDIFF('day',order_purchase_timestamp,order_delivered_carrier_date)<=3 THEN 'a up to 3 days'
            WHEN DATEDIFF('day',order_purchase_timestamp,order_delivered_carrier_date)<=7 THEN 'b 4-7 days'
            ELSE 'c more than 7 days' END handover,
       COUNT(*) orders,
       ROUND(AVG(CASE WHEN order_delivered_customer_date>order_estimated_delivery_date THEN 1.0 ELSE 0 END),3) late_rate
FROM orders
WHERE order_status='delivered' AND order_delivered_customer_date IS NOT NULL AND order_delivered_carrier_date IS NOT NULL
GROUP BY 1 ORDER BY 1;
