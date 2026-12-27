-- Finding 4a: May 2018 item lines are duplicated (raw vs one copy per identical line)
WITH x AS (
  SELECT strftime(o.order_purchase_timestamp,'%Y-%m') AS ym, i.order_id, i.product_id, i.seller_id, i.price, i.freight_value, COUNT(*) AS c
  FROM items i JOIN orders o USING(order_id)
  WHERE o.order_purchase_timestamp >= '2018-03-01' AND o.order_purchase_timestamp < '2018-10-01'
  GROUP BY ALL)
SELECT ym, SUM(c) AS item_lines, COUNT(DISTINCT order_id) AS orders,
       ROUND(SUM(c*(price+freight_value)),0) AS gmv_raw,
       ROUND(SUM(price+freight_value),0) AS gmv_one_copy,
       SUM(CASE WHEN c>1 THEN 1 ELSE 0 END) AS duplicated_line_groups
FROM x GROUP BY 1 ORDER BY 1;

-- Items per order by month
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') AS ym,
       ROUND(COUNT(*)*1.0/COUNT(DISTINCT o.order_id),2) AS items_per_order,
       ROUND(SUM(i.price+i.freight_value)/COUNT(DISTINCT o.order_id),0) AS order_value
FROM orders o JOIN items i USING(order_id)
WHERE o.order_purchase_timestamp >= '2018-03-01' AND o.order_purchase_timestamp < '2018-10-01'
GROUP BY 1 ORDER BY 1;

-- Finding 4b: freight outliers Jun-Aug 2018 (whole-number freight values)
SELECT CASE WHEN o.order_purchase_timestamp >= '2018-06-01' AND o.order_purchase_timestamp < '2018-09-01' THEN 'Jun-Aug 2018' ELSE 'other months' END AS period,
       COUNT(*) AS items,
       SUM(CASE WHEN i.freight_value>200 THEN 1 ELSE 0 END) AS freight_over_200,
       SUM(CASE WHEN i.freight_value>200 AND i.freight_value=FLOOR(i.freight_value) THEN 1 ELSE 0 END) AS freight_over_200_whole_number,
       ROUND(SUM(i.freight_value),0) AS freight_total,
       ROUND(SUM(CASE WHEN i.freight_value>200 THEN i.freight_value ELSE 0 END),0) AS freight_over_200_total,
       ROUND(100.0*SUM(CASE WHEN i.freight_value>200 THEN i.freight_value ELSE 0 END)/SUM(i.freight_value),1) AS pct_freight_over_200,
       SUM(CASE WHEN i.freight_value>i.price THEN 1 ELSE 0 END) AS freight_above_price
FROM items i JOIN orders o USING(order_id)
GROUP BY 1 ORDER BY 1;

-- Monthly average and median freight
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') AS ym, ROUND(AVG(i.freight_value),2) AS avg_freight, ROUND(MEDIAN(i.freight_value),2) AS median_freight
FROM items i JOIN orders o USING(order_id)
WHERE o.order_purchase_timestamp >= '2018-03-01' AND o.order_purchase_timestamp < '2018-10-01'
GROUP BY 1 ORDER BY 1;

-- Sellers behind the Jun-Aug freight outliers
SELECT COUNT(DISTINCT i.seller_id) AS sellers, COUNT(*) AS items
FROM items i JOIN orders o USING(order_id)
WHERE i.freight_value>200 AND o.order_purchase_timestamp >= '2018-06-01' AND o.order_purchase_timestamp < '2018-09-01';
