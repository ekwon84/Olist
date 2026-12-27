-- Question: does the data match the assumptions in TEST_PLAN.md?
-- Engine: DuckDB, with one table per Olist CSV file.

-- 1. customer_id is new for every order, while customer_unique_id identifies the person.
SELECT COUNT(DISTINCT customer_id) AS customer_ids, COUNT(DISTINCT customer_unique_id) AS customers
FROM customers;

-- 2. The first and last months are nearly empty.
SELECT strftime(order_purchase_timestamp, '%Y-%m') AS month, COUNT(*) AS orders
FROM orders
GROUP BY month
ORDER BY month;

-- 3. Promised dates have no time of day, so same-day deliveries look late if timestamps are compared.
SELECT COUNT(*) AS same_day_but_looks_late
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date > order_estimated_delivery_date
  AND order_delivered_customer_date::DATE = order_estimated_delivery_date::DATE;

-- 4. Joining items to payments repeats payment rows.
SELECT (SELECT ROUND(SUM(payment_value)) FROM payments) AS true_total,
       (SELECT ROUND(SUM(payment_value)) FROM items JOIN payments USING (order_id)) AS inflated_total;

-- 5. Delivered orders by state: which states are too small to compare?
SELECT customer_state, COUNT(*) AS delivered_orders
FROM orders
JOIN customers USING (customer_id)
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
GROUP BY customer_state
ORDER BY delivered_orders;
