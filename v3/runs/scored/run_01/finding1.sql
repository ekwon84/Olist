-- Finding 1: late delivery drives low review scores (order-level, delivered orders with a review)
WITH rv AS (SELECT order_id, AVG(review_score) s FROM reviews GROUP BY 1),
d AS (
  SELECT o.order_id, DATEDIFF('day', o.order_estimated_delivery_date, o.order_delivered_customer_date) days_late, rv.s
  FROM orders o JOIN rv USING(order_id)
  WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL)
SELECT CASE WHEN days_late<=0 THEN 'a on time or early'
            WHEN days_late<=3 THEN 'b 1-3 days late'
            WHEN days_late<=7 THEN 'c 4-7 days late'
            WHEN days_late<=14 THEN 'd 8-14 days late'
            ELSE 'e more than 14 days late' END bucket,
       COUNT(*) orders,
       ROUND(AVG(s),2) avg_score,
       ROUND(AVG(CASE WHEN s<=2 THEN 1.0 ELSE 0 END),3) share_1_2_star
FROM d GROUP BY 1 ORDER BY 1;
-- overall late share
SELECT COUNT(*) delivered_with_date,
       ROUND(AVG(CASE WHEN order_delivered_customer_date>order_estimated_delivery_date THEN 1.0 ELSE 0 END),4) late_share
FROM orders WHERE order_status='delivered' AND order_delivered_customer_date IS NOT NULL;
