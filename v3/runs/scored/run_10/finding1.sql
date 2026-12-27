-- Finding 1: late delivery goes with much lower review scores.
-- Unit: delivered orders (status delivered, delivered date present). Late = delivered after estimated date.
-- Reviews are joined on order_id; one order can have more than one review row, so counts are review rows.
WITH d AS (
  SELECT o.order_id,
         CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 'late' ELSE 'on time' END AS st,
         date_diff('day', o.order_estimated_delivery_date, o.order_delivered_customer_date) AS days_vs_est
  FROM orders o
  WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
)
SELECT d.st,
       COUNT(DISTINCT d.order_id) AS orders,
       ROUND(100.0 * COUNT(DISTINCT d.order_id) / SUM(COUNT(DISTINCT d.order_id)) OVER (), 1) AS share_pct,
       COUNT(r.review_id) AS review_rows,
       ROUND(AVG(r.review_score), 2) AS avg_review_score,
       ROUND(100.0 * AVG(CASE WHEN r.review_score <= 2 THEN 1.0 ELSE 0 END), 1) AS pct_1_or_2_star,
       ROUND(AVG(d.days_vs_est), 1) AS avg_days_vs_estimate
FROM d LEFT JOIN reviews r USING (order_id)
GROUP BY d.st
ORDER BY d.st;

-- Size of the lateness among late orders
SELECT COUNT(*) AS late_orders,
       ROUND(quantile_cont(date_diff('day', order_estimated_delivery_date, order_delivered_customer_date), 0.5), 1) AS median_days_late
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date > order_estimated_delivery_date;

-- Late share by purchase month (delivered orders)
SELECT strftime(order_purchase_timestamp, '%Y-%m') AS ym,
       COUNT(*) AS delivered_orders,
       ROUND(100.0 * AVG(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END), 1) AS pct_late
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
  AND order_purchase_timestamp >= '2017-01-01' AND order_purchase_timestamp < '2018-09-01'
GROUP BY 1 ORDER BY 1;
