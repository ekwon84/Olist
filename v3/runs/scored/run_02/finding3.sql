-- Finding 3: review scores collapsed for about four weeks in late May to June 2018, not explained by lateness
-- Population: all reviews (one review per order kept, latest creation date), grouped by review creation date.
-- Window used: review_creation_date 2018-06-04 to 2018-06-24 (the weeks where 1-star share was above 50%).
-- Query A: weekly score mix, April to August 2018
WITH rv AS (
  SELECT * FROM (SELECT r.*, ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY review_creation_date DESC, review_id) rn FROM reviews r) WHERE rn = 1)
SELECT strftime(review_creation_date, '%Y-%W') wk, MIN(review_creation_date)::DATE week_start,
  COUNT(*) reviews, ROUND(AVG(review_score), 2) avg_score,
  ROUND(100.0 * AVG(CASE WHEN review_score = 1 THEN 1 ELSE 0 END), 1) one_star_pct,
  ROUND(100.0 * AVG(CASE WHEN review_score = 5 THEN 1 ELSE 0 END), 1) five_star_pct
FROM rv
WHERE review_creation_date >= '2018-04-01' AND review_creation_date < '2018-09-01'
GROUP BY 1 ORDER BY 1;

-- Query B: window vs rest of April-August 2018, with on-time share of 1-star reviews
WITH rv AS (
  SELECT * FROM (SELECT r.*, ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY review_creation_date DESC, review_id) rn FROM reviews r) WHERE rn = 1),
j AS (
  SELECT rv.review_score, rv.review_creation_date,
    (rv.review_creation_date >= '2018-06-04' AND rv.review_creation_date < '2018-06-25') AS in_window,
    (o.order_delivered_customer_date <= o.order_estimated_delivery_date) AS on_time
  FROM rv JOIN orders o USING (order_id)
  WHERE rv.review_creation_date >= '2018-04-01' AND rv.review_creation_date < '2018-09-01'
)
SELECT in_window, COUNT(*) reviews, ROUND(AVG(review_score), 2) avg_score,
  ROUND(100.0 * AVG(CASE WHEN review_score = 1 THEN 1 ELSE 0 END), 1) one_star_pct,
  COUNT(*) FILTER (WHERE review_score = 1) one_star_n,
  COUNT(*) FILTER (WHERE review_score = 1 AND on_time) one_star_on_time_n,
  ROUND(100.0 * COUNT(*) FILTER (WHERE review_score = 1 AND on_time) / NULLIF(COUNT(*) FILTER (WHERE review_score = 1), 0), 1) one_star_on_time_pct
FROM j GROUP BY 1 ORDER BY 1;

-- Query C: same-period on-time 1-star share, all reviews by on-time status inside window
WITH rv AS (
  SELECT * FROM (SELECT r.*, ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY review_creation_date DESC, review_id) rn FROM reviews r) WHERE rn = 1)
SELECT (o.order_delivered_customer_date <= o.order_estimated_delivery_date) on_time,
  COUNT(*) reviews, ROUND(100.0 * AVG(CASE WHEN rv.review_score = 1 THEN 1 ELSE 0 END), 1) one_star_pct
FROM rv JOIN orders o USING (order_id)
WHERE rv.review_creation_date >= '2018-06-04' AND rv.review_creation_date < '2018-06-25'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1 ORDER BY 1;

-- Query D: comment keywords in 1-star reviews, window vs other 1-star reviews (Apr-Aug 2018)
WITH rv AS (
  SELECT * FROM (SELECT r.*, ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY review_creation_date DESC, review_id) rn FROM reviews r) WHERE rn = 1),
j AS (
  SELECT rv.review_comment_message m, (rv.review_creation_date >= '2018-06-04' AND rv.review_creation_date < '2018-06-25') AS in_window
  FROM rv WHERE rv.review_score = 1 AND rv.review_comment_message IS NOT NULL
    AND rv.review_creation_date >= '2018-04-01' AND rv.review_creation_date < '2018-09-01')
SELECT in_window, COUNT(*) one_star_with_comment,
  ROUND(100.0 * AVG(CASE WHEN lower(m) LIKE '%prazo%' THEN 1 ELSE 0 END), 1) mentions_deadline_pct,
  ROUND(100.0 * AVG(CASE WHEN lower(m) LIKE '%entreg%' THEN 1 ELSE 0 END), 1) mentions_delivery_pct,
  ROUND(100.0 * AVG(CASE WHEN lower(m) LIKE '%não recebi%' OR lower(m) LIKE '%nao recebi%' THEN 1 ELSE 0 END), 1) not_received_pct
FROM j GROUP BY 1 ORDER BY 1;
