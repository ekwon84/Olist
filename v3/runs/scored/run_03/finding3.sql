-- Finding 3: North/Northeast customers wait longer and pay more freight
-- Delivery speed and lateness by region: SP vs North/Northeast states (delivered orders)
WITH g AS (
  SELECT CASE WHEN cu.customer_state='SP' THEN 'SP'
              WHEN cu.customer_state IN ('AC','AL','AM','AP','BA','CE','MA','PA','PB','PE','PI','RN','RO','RR','SE','TO') THEN 'North/Northeast'
              ELSE 'Other states' END AS region,
         o.order_id,
         date_diff('day', o.order_purchase_timestamp, o.order_delivered_customer_date) AS days_to_deliver,
         CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END AS late
  FROM orders o JOIN customers cu ON cu.customer_id=o.customer_id
  WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL
)
SELECT region, COUNT(*) AS orders,
       ROUND(AVG(days_to_deliver),1) AS avg_days_to_deliver,
       ROUND(100.0*AVG(late),2) AS late_pct
FROM g GROUP BY 1 ORDER BY 1;
-- Freight share of order value by customer state (delivered/shipped orders with items)
SELECT cu.customer_state AS state,
       COUNT(DISTINCT i.order_id) AS orders,
       ROUND(SUM(i.price),0) AS item_revenue,
       ROUND(SUM(i.freight_value),0) AS freight,
       ROUND(100.0*SUM(i.freight_value)/SUM(i.price+i.freight_value),1) AS freight_pct_of_total,
       ROUND(AVG(date_diff('day', o.order_purchase_timestamp, o.order_delivered_customer_date)),1) AS avg_days_to_deliver
FROM items i
JOIN orders o ON o.order_id=i.order_id
JOIN customers cu ON cu.customer_id=o.customer_id
WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1 ORDER BY freight_pct_of_total DESC;
