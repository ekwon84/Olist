-- Finding 1: late deliveries drive low review scores
-- Delivered orders with a delivery date and a review; late = delivered after estimated date
WITH base AS (
  SELECT o.order_id,
         (o.order_delivered_customer_date > o.order_estimated_delivery_date) AS is_late
  FROM orders o
  WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
)
SELECT CASE WHEN b.is_late THEN 'late' ELSE 'on time' END AS delivery,
       COUNT(*) AS orders,
       ROUND(AVG(r.review_score), 2) AS avg_review_score,
       ROUND(100.0 * AVG(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END), 1) AS pct_1_2_star,
       ROUND(100.0 * AVG(CASE WHEN r.review_score = 5 THEN 1 ELSE 0 END), 1) AS pct_5_star
FROM base b JOIN reviews r USING (order_id)
GROUP BY 1 ORDER BY 1;

-- Share of delivered orders that were late (all delivered orders with a delivery date)
SELECT ROUND(100.0 * AVG(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END), 2) AS pct_late_of_delivered,
       COUNT(*) AS delivered_orders
FROM orders WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL;

-- Average days past the estimated date for late orders
SELECT ROUND(AVG(date_diff('day', order_estimated_delivery_date, order_delivered_customer_date)), 1) AS avg_days_late
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date > order_estimated_delivery_date;
