-- Headline: share of people (customer_unique_id) with more than one order, all statuses
SELECT 'all orders' AS basis, count(*) AS customers, count(*) FILTER (n>1) AS repeat_customers,
       round(100.0*count(*) FILTER (n>1)/count(*),3) AS pct_repeat, max(n) AS max_orders
FROM (SELECT customer_unique_id, count(DISTINCT order_id) n FROM orders JOIN customers USING(customer_id) GROUP BY 1)
UNION ALL
SELECT 'excl. canceled/unavailable', count(*), count(*) FILTER (n>1), round(100.0*count(*) FILTER (n>1)/count(*),3), max(n)
FROM (SELECT customer_unique_id, count(DISTINCT order_id) n FROM orders JOIN customers USING(customer_id)
      WHERE order_status NOT IN ('canceled','unavailable') GROUP BY 1)
UNION ALL
SELECT 'delivered only', count(*), count(*) FILTER (n>1), round(100.0*count(*) FILTER (n>1)/count(*),3), max(n)
FROM (SELECT customer_unique_id, count(DISTINCT order_id) n FROM orders JOIN customers USING(customer_id)
      WHERE order_status='delivered' GROUP BY 1)
UNION ALL
SELECT 'ordered on more than one calendar day', count(*), count(*) FILTER (n>1), round(100.0*count(*) FILTER (n>1)/count(*),3), max(n)
FROM (SELECT customer_unique_id, count(DISTINCT order_purchase_timestamp::DATE) n FROM orders JOIN customers USING(customer_id) GROUP BY 1);

-- Follow-up time: customers whose first order was Jan-Aug 2017, repeat within 365 days
WITH o AS (SELECT customer_unique_id c, order_purchase_timestamp t,
                  row_number() OVER (PARTITION BY customer_unique_id ORDER BY order_purchase_timestamp, order_id) rn
           FROM orders JOIN customers USING(customer_id)),
f AS (SELECT a.c, bool_or(b.t <= a.t + INTERVAL 365 DAY) AS rep
      FROM o a LEFT JOIN o b ON a.c=b.c AND b.rn=2
      WHERE a.rn=1 AND a.t>='2017-01-01' AND a.t<'2017-09-01' GROUP BY 1)
SELECT count(*) customers, count(*) FILTER (rep) repeat_365d, round(100.0*count(*) FILTER (rep)/count(*),3) pct FROM f;
