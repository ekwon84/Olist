-- Item sales = sum(items.price), dated by purchase timestamp.
WITH s AS (SELECT o.order_id, price, order_status st, year(order_purchase_timestamp) y, month(order_purchase_timestamp) m
           FROM items JOIN orders o USING(order_id)),
b AS (
 SELECT 'Jan-Aug, all statuses (headline)' basis, * FROM s WHERE m<=8
 UNION ALL SELECT 'Jan-Aug, excl. canceled/unavailable', * FROM s WHERE m<=8 AND st NOT IN ('canceled','unavailable')
 UNION ALL SELECT 'Jan-Aug, delivered only', * FROM s WHERE m<=8 AND st='delivered'
 UNION ALL SELECT 'Full calendar years as recorded (2018 incomplete)', * FROM s)
SELECT basis, round(sum(price) FILTER (y=2017),2) sales_2017, round(sum(price) FILTER (y=2018),2) sales_2018,
  round(100*(sum(price) FILTER (y=2018)/sum(price) FILTER (y=2017)-1),2) pct_change,
  count(DISTINCT order_id) FILTER (y=2017) orders_2017, count(DISTINCT order_id) FILTER (y=2018) orders_2018,
  round(100*(count(DISTINCT order_id) FILTER (y=2018)/count(DISTINCT order_id) FILTER (y=2017)-1),2) pct_change_orders,
  round(sum(price) FILTER (y=2017)/count(DISTINCT order_id) FILTER (y=2017),2) per_order_2017,
  round(sum(price) FILTER (y=2018)/count(DISTINCT order_id) FILTER (y=2018),2) per_order_2018
FROM b GROUP BY 1 ORDER BY 1;

-- Year-on-year change by month, and data coverage at the end
SELECT month(order_purchase_timestamp) m, round(sum(price) FILTER (year(order_purchase_timestamp)=2017),2) s2017,
 round(sum(price) FILTER (year(order_purchase_timestamp)=2018),2) s2018, round(100*(s2018/s2017-1),1) pct_change,
 max(order_purchase_timestamp) FILTER (year(order_purchase_timestamp)=2018) last_2018
FROM items JOIN orders USING(order_id) GROUP BY 1 ORDER BY 1;
