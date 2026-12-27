-- Finding 5: freight burden, North and Northeast customers vs Sao Paulo
SELECT CASE WHEN c.customer_state = 'SP' THEN 'SP'
            WHEN c.customer_state IN ('AC','AM','AP','PA','RO','RR','TO','MA','PI','CE','RN','PB','PE','AL','SE','BA') THEN 'North/Northeast'
            ELSE 'Other' END AS region,
       COUNT(*) AS items,
       ROUND(SUM(i.freight_value) * 100.0 / SUM(i.price), 1) AS freight_pct_of_price,
       ROUND(AVG(i.freight_value), 2) AS avg_freight_per_item
FROM items i JOIN orders o USING(order_id) JOIN customers c USING(customer_id)
GROUP BY 1 ORDER BY 3 DESC;
-- Freight share by customer state (highest)
SELECT c.customer_state, COUNT(*) AS items, ROUND(SUM(i.freight_value) * 100.0 / SUM(i.price), 1) AS freight_pct_of_price
FROM items i JOIN orders o USING(order_id) JOIN customers c USING(customer_id)
GROUP BY 1 HAVING COUNT(*) >= 300 ORDER BY 3 DESC LIMIT 6;
