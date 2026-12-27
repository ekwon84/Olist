-- Finding 1: order volume slipped after Q1 2018, and the drop is outside Sao Paulo.
-- Unit: one row in orders = one order. Window: Jan 2018 - Aug 2018 (Sep 2018 has 1 order, so it is excluded as incomplete).
-- Orders table has no duplicate order_id, so no de-duplication is needed here.
-- Part A: orders per month
SELECT strftime(order_purchase_timestamp,'%Y-%m') AS month, COUNT(*) AS orders
FROM orders
WHERE order_purchase_timestamp >= '2017-01-01' AND order_purchase_timestamp < '2018-09-01'
GROUP BY 1 ORDER BY 1;

-- Part B: average orders per month, Q1 2018 vs Jun-Aug 2018, by region (SP vs rest of Brazil)
WITH o AS (
  SELECT o.order_id, c.customer_state AS st, strftime(o.order_purchase_timestamp,'%m') AS mm
  FROM orders o JOIN customers c USING(customer_id)
  WHERE o.order_purchase_timestamp >= '2018-01-01' AND o.order_purchase_timestamp < '2018-09-01'
), g AS (
  SELECT CASE WHEN st='SP' THEN 'SP' ELSE 'Rest of Brazil' END AS region,
    SUM(CASE WHEN mm IN ('01','02','03') THEN 1 ELSE 0 END)/3.0 AS q1_per_month,
    SUM(CASE WHEN mm IN ('06','07','08') THEN 1 ELSE 0 END)/3.0 AS summer_per_month
  FROM o GROUP BY 1
)
SELECT region, ROUND(q1_per_month,0) q1_per_month, ROUND(summer_per_month,0) jun_aug_per_month,
  ROUND(100*(summer_per_month-q1_per_month)/q1_per_month,1) pct_change
FROM g
UNION ALL
SELECT 'All Brazil', ROUND(SUM(q1_per_month),0), ROUND(SUM(summer_per_month),0), ROUND(100*(SUM(summer_per_month)-SUM(q1_per_month))/SUM(q1_per_month),1) FROM g
ORDER BY 1;

-- Part C: states with at least 300 orders per month in Q1 2018, change Q1 vs Jun-Aug
WITH o AS (
  SELECT c.customer_state AS st, strftime(o.order_purchase_timestamp,'%m') AS mm
  FROM orders o JOIN customers c USING(customer_id)
  WHERE o.order_purchase_timestamp >= '2018-01-01' AND o.order_purchase_timestamp < '2018-09-01'
), s AS (
  SELECT st, SUM(CASE WHEN mm IN ('01','02','03') THEN 1 ELSE 0 END)/3.0 q1, SUM(CASE WHEN mm IN ('06','07','08') THEN 1 ELSE 0 END)/3.0 summer
  FROM o GROUP BY 1
)
SELECT st, ROUND(q1,0) q1_per_month, ROUND(summer,0) jun_aug_per_month, ROUND(100*(summer-q1)/q1,1) pct_change
FROM s WHERE q1 >= 300 ORDER BY pct_change;

-- Part D: year-on-year, Jan-Aug 2018 vs Jan-Aug 2017 (orders)
SELECT strftime(order_purchase_timestamp,'%Y') AS year, COUNT(*) AS orders_jan_aug
FROM orders
WHERE strftime(order_purchase_timestamp,'%m') BETWEEN '01' AND '08'
  AND order_purchase_timestamp < '2018-09-01' AND order_purchase_timestamp >= '2017-01-01'
GROUP BY 1 ORDER BY 1;
