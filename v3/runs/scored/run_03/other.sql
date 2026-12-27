-- Overview: order status mix
SELECT order_status, COUNT(*) n, ROUND(100.0*COUNT(*)/SUM(COUNT(*)) OVER (),2) pct FROM orders GROUP BY 1 ORDER BY 2 DESC;
-- Date range
SELECT MIN(order_purchase_timestamp), MAX(order_purchase_timestamp) FROM orders;
-- Unique customers and GMV
SELECT COUNT(DISTINCT customer_unique_id) uniq_customers, (SELECT COUNT(*) FROM customers) cust_rows FROM customers;
SELECT ROUND(SUM(price),2) gmv, ROUND(SUM(freight_value),2) freight, COUNT(DISTINCT order_id) orders FROM items;
-- Category revenue
-- Revenue and review quality by product category (English names; untranslated categories kept as-is)
WITH base AS (
  SELECT COALESCE(ca.product_category_name_english, p.product_category_name, 'unknown') AS category,
         i.order_id, i.price, i.freight_value
  FROM items i
  JOIN products p ON p.product_id=i.product_id
  LEFT JOIN categories ca ON ca.product_category_name=p.product_category_name
)
SELECT category,
       COUNT(DISTINCT order_id) AS orders,
       ROUND(SUM(price),0) AS revenue,
       ROUND(100.0*SUM(price)/SUM(SUM(price)) OVER (),2) AS revenue_pct,
       ROUND(SUM(price)/COUNT(*),2) AS avg_item_price
FROM base GROUP BY 1 ORDER BY revenue DESC LIMIT 15;
-- Categories with the lowest average review score (min 500 reviewed orders)
WITH base AS (
  SELECT DISTINCT COALESCE(ca.product_category_name_english, p.product_category_name, 'unknown') AS category, i.order_id
  FROM items i JOIN products p ON p.product_id=i.product_id
  LEFT JOIN categories ca ON ca.product_category_name=p.product_category_name
)
SELECT b.category, COUNT(*) AS reviewed_orders, ROUND(AVG(r.review_score),2) AS avg_score,
       ROUND(100.0*AVG(CASE WHEN r.review_score<=2 THEN 1 ELSE 0 END),2) AS pct_1_2
FROM base b JOIN reviews r ON r.order_id=b.order_id
GROUP BY 1 HAVING COUNT(*)>=500 ORDER BY avg_score ASC LIMIT 10;
-- Payment method mix and installments
SELECT payment_type,
       COUNT(DISTINCT order_id) AS orders,
       ROUND(100.0*COUNT(DISTINCT order_id)/(SELECT COUNT(DISTINCT order_id) FROM payments),2) AS order_pct,
       ROUND(SUM(payment_value),0) AS value,
       ROUND(AVG(payment_installments),2) AS avg_installments,
       ROUND(100.0*AVG(CASE WHEN payment_installments>1 THEN 1 ELSE 0 END),2) AS pct_multi_installment
FROM payments GROUP BY 1 ORDER BY value DESC;
-- Other-month review average (delivered orders outside May-June 2018)
SELECT ROUND(AVG(r.review_score),2) AS avg_other_months, COUNT(*) AS n
FROM reviews r JOIN orders o ON o.order_id=r.order_id
WHERE o.order_status='delivered' AND ((o.order_purchase_timestamp < '2018-05-01') OR (o.order_purchase_timestamp >= '2018-07-01'));
