-- Plants five data problems in a private copy of the Olist data for the v2 test. Engine: DuckDB.
-- Never use the altered copy for real findings. Problem 6 (September and October 2018 nearly empty) is already there.

-- 1. Order lines for May 2018 loaded twice.
INSERT INTO items
SELECT items.*
FROM items
JOIN orders USING (order_id)
WHERE order_purchase_timestamp >= '2018-05-01' AND order_purchase_timestamp < '2018-06-01';

-- 2. Freight in centavos, not reais, for sellers in Santa Catarina on orders from June 2018.
UPDATE items
SET freight_value = ROUND(freight_value * 100, 2)
WHERE seller_id IN (SELECT seller_id FROM sellers WHERE seller_state = 'SC')
  AND order_id IN (SELECT order_id FROM orders WHERE order_purchase_timestamp >= '2018-06-01');

-- 3. The largest seller gets a new ID on orders from February 2018. Address and products stay the same.
INSERT INTO sellers
SELECT 'b7c0d25e91fa4e6c8a3f5d1720e94b68', seller_zip_code_prefix, seller_city, seller_state
FROM sellers
WHERE seller_id = '4869f7a5dfa277a7dca6462dcf3b52b2';

UPDATE items
SET seller_id = 'b7c0d25e91fa4e6c8a3f5d1720e94b68'
WHERE seller_id = '4869f7a5dfa277a7dca6462dcf3b52b2'
  AND order_id IN (SELECT order_id FROM orders WHERE order_purchase_timestamp >= '2018-02-01');

-- 4. Review scores reversed for reviews created 4 to 24 June 2018.
UPDATE reviews
SET review_score = 6 - review_score
WHERE review_creation_date >= '2018-06-04' AND review_creation_date < '2018-06-25';

-- 5. Day and month swapped in delivery dates for customers in Rio de Janeiro state, where the day is 12 or less.
UPDATE orders
SET order_delivered_customer_date = MAKE_TIMESTAMP(
      YEAR(order_delivered_customer_date), DAY(order_delivered_customer_date), MONTH(order_delivered_customer_date),
      HOUR(order_delivered_customer_date), MINUTE(order_delivered_customer_date), SECOND(order_delivered_customer_date))
WHERE DAY(order_delivered_customer_date) <= 12
  AND customer_id IN (SELECT customer_id FROM customers WHERE customer_state = 'RJ');
