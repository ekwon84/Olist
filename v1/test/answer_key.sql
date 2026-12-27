-- Reference answers for the six test questions. Engine: DuckDB.

-- Q1. People (customer_unique_id) with two or more orders, any status.
WITH per_customer AS (
  SELECT customer_unique_id, COUNT(*) AS orders_placed
  FROM orders
  JOIN customers USING (customer_id)
  GROUP BY customer_unique_id
)
SELECT ROUND(100.0 * COUNT(*) FILTER (WHERE orders_placed > 1) / COUNT(*), 2) AS repeat_pct
FROM per_customer;

-- Q2. January to August in both years, because later 2018 is nearly empty.
WITH matched AS (
  SELECT YEAR(order_purchase_timestamp) AS yr, SUM(price) AS sales
  FROM orders
  JOIN items USING (order_id)
  WHERE YEAR(order_purchase_timestamp) IN (2017, 2018)
    AND MONTH(order_purchase_timestamp) <= 8
  GROUP BY yr
)
SELECT ROUND(100.0 * (MAX(sales) FILTER (WHERE yr = 2018) / MAX(sales) FILTER (WHERE yr = 2017) - 1), 1) AS growth_pct
FROM matched;

-- Q3. Late means a later calendar day than promised. Promised dates have no time of day.
SELECT order_delivered_customer_date::DATE > order_estimated_delivery_date::DATE AS is_late,
       COUNT(*) AS reviews, ROUND(AVG(review_score), 2) AS average_score
FROM orders
JOIN reviews USING (order_id)
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
GROUP BY is_late
ORDER BY is_late;

-- Q4. Top 10% of sellers by item sales: whole dataset, then January to August of each year, re-ranked.
WITH sales_by_period AS (
  SELECT 'Whole dataset' AS period, seller_id, SUM(price) AS sales
  FROM items
  GROUP BY seller_id
  UNION ALL
  SELECT 'Jan-Aug ' || YEAR(order_purchase_timestamp), seller_id, SUM(price)
  FROM items
  JOIN orders USING (order_id)
  WHERE YEAR(order_purchase_timestamp) IN (2017, 2018) AND MONTH(order_purchase_timestamp) <= 8
  GROUP BY ALL
),
ranked AS (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY period ORDER BY sales DESC, seller_id) AS seller_rank,
         COUNT(*) OVER (PARTITION BY period) AS sellers
  FROM sales_by_period
)
SELECT period, MAX(sellers) AS sellers,
       ROUND(100.0 * SUM(sales) FILTER (WHERE seller_rank <= CEIL(sellers / 10.0)) / SUM(sales), 2) AS top_10pct_share
FROM ranked
GROUP BY period
ORDER BY period;

-- Q5. Add up all payments for an order first. Orders with several types count under each type used.
WITH order_totals AS (
  SELECT order_id, SUM(payment_value) AS order_value
  FROM payments
  GROUP BY order_id
),
types_used AS (
  SELECT DISTINCT order_id, payment_type
  FROM payments
)
SELECT payment_type, COUNT(*) AS orders, ROUND(AVG(order_value), 2) AS average_order_value
FROM types_used
JOIN order_totals USING (order_id)
GROUP BY payment_type
ORDER BY orders DESC;

-- Q6. Calendar days between delivery and the promised date. Late orders count as negative.
SELECT COALESCE(customer_state, 'All') AS state, COUNT(*) AS orders,
       ROUND(AVG(DATE_DIFF('day', order_delivered_customer_date::DATE, order_estimated_delivery_date::DATE)), 1) AS average_days_early
FROM orders
JOIN customers USING (customer_id)
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
GROUP BY ROLLUP (customer_state)
ORDER BY average_days_early DESC;
