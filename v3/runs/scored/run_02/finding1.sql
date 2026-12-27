-- Finding 1: late deliveries drive low ratings
-- Population: orders with status 'delivered', a delivered date, and a review.
-- Scope: purchased 2017-01-01 to 2018-08-31 (full months).
-- Late = delivered date after estimated delivery date.
-- Reviews: 547 orders have 2+ review rows, so one review per order is kept (latest creation date).
-- Query A: by lateness band
WITH rev1 AS (
  SELECT order_id, review_score FROM (
    SELECT order_id, review_score, ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY review_creation_date DESC, review_id) rn
    FROM reviews) WHERE rn = 1),
base AS (
  SELECT o.order_id,
    o.order_delivered_customer_date, o.order_estimated_delivery_date,
    DATE_DIFF('day', o.order_estimated_delivery_date, o.order_delivered_customer_date) AS days_vs_estimate,
    r.review_score
  FROM orders o JOIN rev1 r USING (order_id)
  WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
    AND o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-09-01'
)
SELECT CASE WHEN order_delivered_customer_date <= order_estimated_delivery_date THEN 'a. on time or early'
            WHEN days_vs_estimate <= 7 THEN 'b. up to 7 days late (incl. same day)'
            WHEN days_vs_estimate <= 14 THEN 'c. 8-14 days late'
            ELSE 'd. 15+ days late' END AS band,
  COUNT(*) AS orders,
  ROUND(AVG(review_score), 2) AS avg_score,
  ROUND(100.0 * AVG(CASE WHEN review_score <= 2 THEN 1 ELSE 0 END), 1) AS one_or_two_star_pct,
  ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS share_of_orders_pct,
  ROUND(100.0 * COUNT(*) FILTER (WHERE review_score <= 2) / SUM(COUNT(*) FILTER (WHERE review_score <= 2)) OVER (), 1) AS share_of_low_reviews_pct
FROM base
GROUP BY 1 ORDER BY 1;

-- Query B: on time vs late in total
WITH rev1 AS (
  SELECT order_id, review_score FROM (
    SELECT order_id, review_score, ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY review_creation_date DESC, review_id) rn
    FROM reviews) WHERE rn = 1)
SELECT (o.order_delivered_customer_date > o.order_estimated_delivery_date) AS late,
  COUNT(*) orders, ROUND(AVG(r.review_score), 2) avg_score,
  ROUND(100.0 * AVG(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END), 1) one_or_two_star_pct
FROM orders o JOIN rev1 r USING (order_id)
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY 1 ORDER BY 1;

-- Query C: share of all delivered orders that were late (no review filter)
SELECT COUNT(*) delivered_orders,
  COUNT(*) FILTER (WHERE order_delivered_customer_date > order_estimated_delivery_date) late_orders,
  ROUND(100.0 * COUNT(*) FILTER (WHERE order_delivered_customer_date > order_estimated_delivery_date) / COUNT(*), 2) late_pct
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
  AND order_purchase_timestamp >= '2017-01-01' AND order_purchase_timestamp < '2018-09-01';
