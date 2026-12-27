-- Finding 2: delivery time and lateness depend on the customer's region.
-- Unit: delivered orders with a delivered date. Region groups are defined in the CASE below.
-- Regions are based on customer_state. Seller state is checked in other.sql.
WITH d AS (
  SELECT o.order_id, c.customer_state,
         CASE WHEN c.customer_state = 'SP' THEN 'SP'
              WHEN c.customer_state IN ('RJ','MG','ES') THEN 'RJ/MG/ES'
              WHEN c.customer_state IN ('PR','SC','RS') THEN 'South'
              WHEN c.customer_state IN ('DF','GO','MT','MS') THEN 'Center-West'
              ELSE 'North/Northeast' END AS region,
         date_diff('day', o.order_purchase_timestamp, o.order_delivered_customer_date) AS days_to_deliver,
         CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END AS is_late
  FROM orders o JOIN customers c USING (customer_id)
  WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
)
SELECT region,
       COUNT(*) AS orders,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS share_of_orders_pct,
       ROUND(AVG(days_to_deliver), 1) AS avg_days_to_deliver,
       ROUND(100.0 * AVG(is_late), 1) AS pct_late,
       ROUND(100.0 * SUM(is_late) / SUM(SUM(is_late)) OVER (), 1) AS share_of_late_orders_pct
FROM d
GROUP BY region
ORDER BY avg_days_to_deliver DESC;

-- Rate by customer state (top states by late count)
SELECT customer_state, COUNT(*) AS orders, ROUND(AVG(days_to_deliver), 1) AS avg_days, ROUND(100.0 * AVG(is_late), 1) AS pct_late
FROM (
  SELECT c.customer_state,
         date_diff('day', o.order_purchase_timestamp, o.order_delivered_customer_date) AS days_to_deliver,
         CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END AS is_late
  FROM orders o JOIN customers c USING (customer_id)
  WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
) t
GROUP BY customer_state
ORDER BY SUM(is_late) DESC
LIMIT 8;
