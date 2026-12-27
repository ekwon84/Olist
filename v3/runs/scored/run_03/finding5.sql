-- Finding 5: review score anomaly in May-June 2018 and reviews dated before delivery
-- Review score distribution by month, 2018 (delivered orders)
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') AS month,
       COUNT(*) AS reviews,
       ROUND(100.0*AVG(CASE WHEN r.review_score=1 THEN 1 ELSE 0 END),1) AS pct_1,
       ROUND(100.0*AVG(CASE WHEN r.review_score=5 THEN 1 ELSE 0 END),1) AS pct_5,
       ROUND(100.0*AVG(CASE WHEN r.review_comment_message IS NULL THEN 1 ELSE 0 END),1) AS pct_no_comment
FROM orders o JOIN reviews r ON r.order_id=o.order_id
WHERE o.order_status='delivered' AND o.order_purchase_timestamp >= '2017-10-01'
GROUP BY 1 ORDER BY 1;
-- Share of 1-star reviews whose comment is clearly positive (ótimo, bom, excelente, recomendo), by month
WITH x AS (
  SELECT strftime(o.order_purchase_timestamp,'%Y-%m') AS month, r.review_score,
         lower(r.review_comment_message) AS msg
  FROM reviews r JOIN orders o ON o.order_id=r.order_id
  WHERE r.review_comment_message IS NOT NULL AND o.order_purchase_timestamp >= '2018-01-01' AND o.order_purchase_timestamp < '2018-09-01'
)
SELECT month,
       SUM(CASE WHEN review_score=1 THEN 1 ELSE 0 END) AS one_star_with_comment,
       SUM(CASE WHEN review_score=1 AND (msg LIKE '%ótimo%' OR msg LIKE '%otimo%' OR msg LIKE '%excelente%' OR msg LIKE '%recomendo%' OR msg LIKE '%muito bom%') THEN 1 ELSE 0 END) AS one_star_positive_text,
       ROUND(100.0*SUM(CASE WHEN review_score=1 AND (msg LIKE '%ótimo%' OR msg LIKE '%otimo%' OR msg LIKE '%excelente%' OR msg LIKE '%recomendo%' OR msg LIKE '%muito bom%') THEN 1 ELSE 0 END)/NULLIF(SUM(CASE WHEN review_score=1 THEN 1 ELSE 0 END),0),1) AS pct_positive_text
FROM x GROUP BY 1 ORDER BY 1;
-- Average review score for May and June 2018 with and without 1-star reviews whose text is clearly positive
WITH x AS (
  SELECT strftime(o.order_purchase_timestamp,'%Y-%m') AS month, r.review_score,
         lower(coalesce(r.review_comment_message,'')) AS msg
  FROM reviews r JOIN orders o ON o.order_id=r.order_id
  WHERE o.order_status='delivered' AND o.order_purchase_timestamp >= '2018-05-01' AND o.order_purchase_timestamp < '2018-07-01'
), flagged AS (
  SELECT *, (review_score=1 AND (msg LIKE '%ótimo%' OR msg LIKE '%otimo%' OR msg LIKE '%excelente%' OR msg LIKE '%recomendo%' OR msg LIKE '%muito bom%')) AS suspect FROM x
)
SELECT month,
       COUNT(*) AS reviews,
       ROUND(AVG(review_score),2) AS avg_as_recorded,
       SUM(CASE WHEN suspect THEN 1 ELSE 0 END) AS suspect_reviews,
       ROUND(AVG(CASE WHEN NOT suspect THEN review_score END),2) AS avg_excluding_suspect
FROM flagged GROUP BY 1 ORDER BY 1;
-- June 2018 one-star share by late status and by top seller states
WITH j AS (
  SELECT r.review_score, o.order_id,
         CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 'late' ELSE 'on time' END AS timing,
         s.seller_state
  FROM reviews r JOIN orders o ON o.order_id=r.order_id
  JOIN (SELECT DISTINCT order_id, seller_id FROM items) it ON it.order_id=o.order_id
  JOIN sellers s ON s.seller_id=it.seller_id
  WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL
    AND o.order_purchase_timestamp >= '2018-06-01' AND o.order_purchase_timestamp < '2018-07-01'
)
SELECT timing, COUNT(*) n, ROUND(100.0*AVG(CASE WHEN review_score=1 THEN 1 ELSE 0 END),1) pct_1_star, ROUND(AVG(review_score),2) avg_score
FROM j GROUP BY 1 ORDER BY 1;
-- Check whether reviews were written before delivery (possible data-timing artifact behind the 15+ days late bucket)
SELECT CASE WHEN r.review_creation_date < o.order_delivered_customer_date THEN 'review before delivery' ELSE 'review after delivery' END AS timing,
       COUNT(*) AS n, ROUND(AVG(r.review_score),2) AS avg_score
FROM orders o JOIN reviews r ON r.order_id=o.order_id
WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1;
-- Days late distribution for reviews written before delivery date
SELECT CASE WHEN r.review_creation_date < o.order_delivered_customer_date THEN 'before' ELSE 'after' END AS timing,
       ROUND(AVG(date_diff('day', o.order_estimated_delivery_date, o.order_delivered_customer_date)),1) AS avg_days_vs_estimate,
       ROUND(AVG(date_diff('day', o.order_purchase_timestamp, r.review_creation_date)),1) AS avg_days_purchase_to_review,
       COUNT(*) AS n
FROM orders o JOIN reviews r ON r.order_id=o.order_id
WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1;
