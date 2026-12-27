-- Finding 4: a burst of 1-star reviews in June 2018 that delivery does not explain
-- Row = review. Window = reviews created 4-24 Jun 2018 (found by daily counts in other.sql / daily query below).
-- Positive wording = comment or title contains a praise keyword (recomend, otimo, muito bom, excelente).
-- Late = delivered after estimated date (orders joined on order_id).
WITH rv AS (
  SELECT r.*, o.order_delivered_customer_date > o.order_estimated_delivery_date AS is_late,
         (r.review_creation_date >= '2018-06-04' AND r.review_creation_date < '2018-06-25') AS in_window,
         (r.review_comment_message ILIKE '%recomend%' OR r.review_comment_message ILIKE '%timo%'
          OR r.review_comment_message ILIKE '%muito bom%' OR r.review_comment_message ILIKE '%excelente%'
          OR r.review_comment_title ILIKE '%recomend%' OR r.review_comment_title ILIKE '%timo%') AS praise
  FROM reviews r JOIN orders o USING (order_id)
  WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
)
-- Window vs rest of 2018 (Jan-Aug), review-level
SELECT CASE WHEN in_window THEN 'window 4-24 Jun 2018' ELSE 'rest of Jan-Aug 2018 reviews' END AS grp,
       count(*) AS reviews,
       round(avg(review_score),2) AS avg_score,
       round(100.0*avg(CASE WHEN review_score=1 THEN 1 ELSE 0 END),1) AS one_star_pct,
       round(100.0*avg(CASE WHEN is_late THEN 1 ELSE 0 END),1) AS late_pct,
       round(100.0*avg(CASE WHEN review_comment_message IS NULL THEN 1 ELSE 0 END),1) AS no_message_pct,
       round(100.0*avg(CASE WHEN praise THEN 1 ELSE 0 END),1) AS praise_text_pct,
       round(100.0*avg(CASE WHEN review_score=1 AND praise THEN 1 ELSE 0 END),1) AS one_star_with_praise_pct_of_all
FROM rv
WHERE review_creation_date >= '2018-01-01' AND review_creation_date < '2018-09-01'
GROUP BY 1 ORDER BY 1;

-- Same comparison for one-star reviews only
WITH rv AS (
  SELECT r.*, o.order_delivered_customer_date > o.order_estimated_delivery_date AS is_late,
         (r.review_creation_date >= '2018-06-04' AND r.review_creation_date < '2018-06-25') AS in_window,
         (r.review_comment_message ILIKE '%recomend%' OR r.review_comment_message ILIKE '%timo%'
          OR r.review_comment_message ILIKE '%muito bom%' OR r.review_comment_message ILIKE '%excelente%'
          OR r.review_comment_title ILIKE '%recomend%' OR r.review_comment_title ILIKE '%timo%') AS praise
  FROM reviews r JOIN orders o USING (order_id)
  WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
)
SELECT CASE WHEN in_window THEN 'window 4-24 Jun 2018' ELSE 'all other reviews' END AS grp,
       count(*) AS one_star_reviews,
       round(100.0*avg(CASE WHEN is_late THEN 1 ELSE 0 END),1) AS late_pct,
       round(100.0*avg(CASE WHEN review_comment_message IS NULL THEN 1 ELSE 0 END),1) AS no_message_pct,
       round(100.0*avg(CASE WHEN praise THEN 1 ELSE 0 END),1) AS praise_text_pct
FROM rv WHERE review_score = 1
GROUP BY 1 ORDER BY 1;

-- Monthly one-star share by review creation month (all reviews), to show the spike
SELECT strftime(review_creation_date,'%Y-%m') AS m,
       count(*) AS reviews,
       round(100.0*avg(CASE WHEN review_score=1 THEN 1 ELSE 0 END),1) AS one_star_pct,
       round(avg(review_score),2) AS avg_score
FROM reviews
WHERE review_creation_date >= '2017-06-01' AND review_creation_date < '2018-09-01'
GROUP BY 1 ORDER BY 1;

-- Daily reviews around the window
SELECT CAST(review_creation_date AS DATE) AS d,
       count(*) AS reviews,
       round(avg(review_score),2) AS avg_score,
       sum(CASE WHEN review_score=1 THEN 1 ELSE 0 END) AS one_star
FROM reviews
WHERE review_creation_date >= '2018-05-25' AND review_creation_date < '2018-07-01'
GROUP BY 1 ORDER BY 1;
