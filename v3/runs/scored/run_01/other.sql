-- Other exploration: data coverage, order status, sellers, June 2018 review dip
SELECT order_status, COUNT(*) n FROM orders GROUP BY 1 ORDER BY 2 DESC;
SELECT MIN(order_purchase_timestamp), MAX(order_purchase_timestamp) FROM orders;
SELECT COUNT(*) items, ROUND(SUM(price),0) item_revenue, ROUND(SUM(freight_value),0) freight, ROUND(SUM(freight_value)/SUM(price),3) freight_ratio FROM items;
SELECT payment_type, COUNT(*) n, ROUND(SUM(payment_value),0) value FROM payments GROUP BY 1 ORDER BY 3 DESC;
-- seller concentration
WITH s AS (SELECT seller_id, SUM(price) rev FROM items GROUP BY 1)
SELECT COUNT(*) sellers, ROUND(SUM(rev) FILTER (WHERE rn<=10)/SUM(rev),3) top10_share FROM (SELECT rev, ROW_NUMBER() OVER (ORDER BY rev DESC) rn FROM s);
SELECT s.seller_state, COUNT(DISTINCT s.seller_id) sellers, ROUND(SUM(i.price),0) revenue, ROUND(SUM(i.price)/(SELECT SUM(price) FROM items),3) share
FROM items i JOIN sellers s USING(seller_id) GROUP BY 1 ORDER BY 3 DESC LIMIT 3;
-- June 2018 review dip: scores by day, 4-24 June
SELECT strftime(review_creation_date,'%Y-%m-%d') d, COUNT(*) n, ROUND(AVG(review_score),2) s
FROM reviews WHERE review_creation_date BETWEEN '2018-05-25' AND '2018-06-30' GROUP BY 1 ORDER BY 1;
