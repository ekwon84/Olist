-- Finding 3: June 2018 one-star review burst
-- Monthly review volume and score by review creation month
SELECT strftime(r.review_creation_date,'%Y-%m') AS ym, COUNT(*) AS reviews,
       SUM(CASE WHEN r.review_score=1 THEN 1 ELSE 0 END) AS one_star,
       ROUND(100.0*AVG(CASE WHEN r.review_score=1 THEN 1 ELSE 0 END),1) AS pct_one_star,
       ROUND(AVG(r.review_score),2) AS avg_score
FROM reviews r GROUP BY 1 ORDER BY 1;

-- Burst window (5-24 June 2018) vs rest of data
SELECT CASE WHEN r.review_creation_date >= '2018-06-05' AND r.review_creation_date < '2018-06-25' THEN 'burst 5-24 Jun 2018'
            WHEN r.review_creation_date >= '2018-06-01' AND r.review_creation_date < '2018-07-01' THEN 'rest of June 2018'
            ELSE 'all other periods' END AS period,
       COUNT(*) AS reviews,
       SUM(CASE WHEN r.review_score=1 THEN 1 ELSE 0 END) AS one_star,
       ROUND(100.0*AVG(CASE WHEN r.review_score=1 THEN 1 ELSE 0 END),1) AS pct_one_star,
       ROUND(100.0*AVG(CASE WHEN r.review_comment_message IS NULL THEN 1 ELSE 0 END),1) AS pct_no_message,
       ROUND(100.0*AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END),1) AS pct_late
FROM reviews r JOIN orders o USING(order_id) GROUP BY 1 ORDER BY 1;

-- Which purchase months and customer states the burst one-star reviews belong to
SELECT strftime(o.order_purchase_timestamp,'%Y-%m') AS purchase_ym, COUNT(*) AS one_star_reviews
FROM reviews r JOIN orders o USING(order_id)
WHERE r.review_score=1 AND r.review_creation_date >= '2018-06-05' AND r.review_creation_date < '2018-06-25'
GROUP BY 1 ORDER BY 2 DESC LIMIT 5;

SELECT cu.customer_state, COUNT(*) AS one_star_reviews
FROM reviews r JOIN orders o USING(order_id) JOIN customers cu USING(customer_id)
WHERE r.review_score=1 AND r.review_creation_date >= '2018-06-05' AND r.review_creation_date < '2018-06-25'
GROUP BY 1 ORDER BY 2 DESC LIMIT 5;

-- Distinct sellers behind the burst one-star reviews
SELECT COUNT(DISTINCT i.seller_id) AS sellers
FROM reviews r JOIN items i USING(order_id)
WHERE r.review_score=1 AND r.review_creation_date >= '2018-06-05' AND r.review_creation_date < '2018-06-25';
