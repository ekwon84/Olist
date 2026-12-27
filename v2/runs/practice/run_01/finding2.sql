-- Corrected views (temporary; the source data is untouched)
-- items: repeated May 2018 rows removed; SC-seller freight from Jun 2018 divided by 100 (stored in centavos)
CREATE OR REPLACE TEMP VIEW c_items AS
SELECT i.* EXCLUDE(freight_value),
  CASE WHEN s.seller_state='SC' AND o.order_purchase_timestamp>='2018-06-01' THEN i.freight_value/100 ELSE i.freight_value END AS freight_value,
  s.seller_state
FROM (SELECT DISTINCT * FROM items) i JOIN orders o USING(order_id) JOIN sellers s USING(seller_id);
-- orders: Rio de Janeiro delivery dates with day and month swapped are swapped back
CREATE OR REPLACE TEMP VIEW c_orders AS
SELECT *, order_status='delivered' AND delivered_at IS NOT NULL AS is_del,
  delivered_at::date > order_estimated_delivery_date::date AS late,
  date_diff('second',order_purchase_timestamp,delivered_at)/86400.0 AS total_days
FROM (SELECT o.*, c.customer_unique_id, c.customer_state,
  CASE WHEN c.customer_state='RJ' AND day(o.order_delivered_customer_date)<=12
   THEN make_timestamp(year(o.order_delivered_customer_date),day(o.order_delivered_customer_date),month(o.order_delivered_customer_date),hour(o.order_delivered_customer_date),minute(o.order_delivered_customer_date),second(o.order_delivered_customer_date))
   ELSE o.order_delivered_customer_date END AS delivered_at
 FROM orders o JOIN customers c USING(customer_id));
-- reviews: scores created 4-24 Jun 2018 are stored reversed (5 as 1); one average score per order
CREATE OR REPLACE TEMP VIEW c_reviews AS
SELECT order_id, avg(CASE WHEN review_creation_date>='2018-06-04' AND review_creation_date<'2018-06-25' THEN 6-review_score ELSE review_score END) AS score
FROM reviews GROUP BY 1;

-- FINDING 2: orders with several sellers / items
CREATE OR REPLACE TEMP VIEW b AS SELECT order_id, CASE WHEN count(DISTINCT seller_id)>1 THEN '3 several sellers' WHEN count(*)>1 THEN '2 one seller, several items' ELSE '1 single item' END k, sum(price) p FROM c_items GROUP BY 1;
-- 2a delivered orders only
SELECT k, count(*) orders, count(score) reviewed, avg(score) avg_score, avg((score<=2)::int) low_rate, count(*) FILTER(score<=2) low_n, avg((score<=2)::int) FILTER(NOT late) low_rate_on_time, avg(late::int) late_rate, avg(p) avg_value FROM b JOIN c_orders USING(order_id) LEFT JOIN c_reviews USING(order_id) WHERE is_del GROUP BY 1 ORDER BY 1;
-- 2b text of low-score comments: non-receipt / partial delivery wording, on-time delivered orders
SELECT k, count(*) low_comments, avg(regexp_matches(lower(m),'n[ãa]o recebi|n[ãa]o foi entregue|n[ãa]o chegou|n[ãa]o veio|faltou|faltando|falta |recebi (apenas|somente|s[óo])|s[óo] (recebi|veio|chegou|mandaram)|incomplet|parcial|n[ãa]o entreg|apenas (um|1)|cad[êe]')::int) missing_share
FROM b JOIN c_orders USING(order_id) JOIN c_reviews c USING(order_id) JOIN (SELECT order_id,string_agg(review_comment_message,' ') m FROM reviews WHERE review_comment_message IS NOT NULL GROUP BY 1) USING(order_id) WHERE is_del AND NOT late AND c.score<=2 GROUP BY 1 ORDER BY 1;
