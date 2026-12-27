-- Finding 3: very few customers come back. Customer = customer_unique_id (one person across customer_ids).
-- Base: all orders placed in the 2016-09 to 2018-10 span.
-- Repeat = customer with 2 or more orders. Gap = days from first to second order.

-- 3a. Share of customers who order again
WITH c AS (SELECT c.customer_unique_id, COUNT(o.order_id) AS n
           FROM customers c JOIN orders o USING (customer_id) GROUP BY 1)
SELECT COUNT(*) AS customers,
       SUM(CASE WHEN n >= 2 THEN 1 ELSE 0 END) AS repeat_customers,
       ROUND(100.0 * AVG(CASE WHEN n >= 2 THEN 1 ELSE 0 END), 2) AS repeat_pct,
       SUM(CASE WHEN n >= 3 THEN 1 ELSE 0 END) AS three_plus_orders
FROM c;

-- 3b. Time from first to second order, and share of repeat buyers who return within 90 days
WITH ord AS (SELECT c.customer_unique_id, o.order_id, o.order_purchase_timestamp AS ts,
                    ROW_NUMBER() OVER (PARTITION BY c.customer_unique_id ORDER BY o.order_purchase_timestamp, o.order_id) AS rn
             FROM orders o JOIN customers c USING (customer_id))
SELECT COUNT(*) AS repeat_customers,
       ROUND(MEDIAN(DATE_DIFF('day', a.ts, b.ts)), 0) AS median_days_to_second_order,
       ROUND(100.0 * AVG(CASE WHEN DATE_DIFF('day', a.ts, b.ts) <= 90 THEN 1 ELSE 0 END), 1) AS pct_second_within_90d
FROM ord a JOIN ord b ON a.customer_unique_id = b.customer_unique_id AND b.rn = 2
WHERE a.rn = 1;

-- 3c. Repeat rate by first-order cohort year (customers whose first order is in that year)
WITH ord AS (SELECT c.customer_unique_id, o.order_purchase_timestamp AS ts,
                    ROW_NUMBER() OVER (PARTITION BY c.customer_unique_id ORDER BY o.order_purchase_timestamp, o.order_id) AS rn,
                    COUNT(*) OVER (PARTITION BY c.customer_unique_id) AS n
             FROM orders o JOIN customers c USING (customer_id))
SELECT strftime(ts, '%Y') AS first_order_year, COUNT(*) AS customers,
       ROUND(100.0 * AVG(CASE WHEN n >= 2 THEN 1 ELSE 0 END), 2) AS repeat_pct
FROM ord WHERE rn = 1 GROUP BY 1 ORDER BY 1;

-- 3d. Do first-order reviews separate repeat from one-time buyers?
WITH ord AS (SELECT c.customer_unique_id, o.order_id,
                    ROW_NUMBER() OVER (PARTITION BY c.customer_unique_id ORDER BY o.order_purchase_timestamp, o.order_id) AS rn,
                    COUNT(*) OVER (PARTITION BY c.customer_unique_id) AS n
             FROM orders o JOIN customers c USING (customer_id) WHERE o.order_status = 'delivered'),
rv AS (SELECT order_id, AVG(review_score) AS s FROM reviews GROUP BY 1)
SELECT CASE WHEN ord.n >= 2 THEN 'repeat buyer' ELSE 'one-time buyer' END AS buyer_type,
       COUNT(*) AS customers_with_delivered_first_order,
       ROUND(AVG(rv.s), 2) AS first_order_avg_review,
       ROUND(100.0 * AVG(CASE WHEN rv.s <= 2 THEN 1 ELSE 0 END), 1) AS first_order_pct_1_or_2_stars
FROM ord LEFT JOIN rv USING (order_id)
WHERE ord.rn = 1
GROUP BY 1 ORDER BY 1;
