-- Sum payment rows to one total per order first, then group by the set of payment types used.
CREATE OR REPLACE TEMP TABLE p AS
SELECT order_id, sum(payment_value) total, string_agg(DISTINCT payment_type,'+' ORDER BY payment_type) mix,
 sum(payment_value) FILTER (payment_type='voucher') voucher_part, any_value(order_status) st
FROM payments JOIN orders USING(order_id) GROUP BY 1;
-- Exclusive groups (headline: credit_card, voucher)
SELECT mix, count(*) orders, round(avg(total),2) avg_order_value, round(median(total),2) median_order_value,
 round(avg(total) FILTER (st='delivered'),2) avg_delivered_only FROM p GROUP BY 1 ORDER BY 2 DESC;
-- Inclusive groups: any order that used the type at all (mixed orders appear in both)
SELECT t.payment_type, count(*) orders, round(avg(total),2) avg_order_value, round(avg(type_amt),2) avg_paid_with_that_type
FROM (SELECT order_id, payment_type, sum(payment_value) type_amt FROM payments GROUP BY 1,2) t JOIN p USING(order_id) GROUP BY 1 ORDER BY 2 DESC;
-- All orders, and the naive per-payment-row voucher mean for contrast
SELECT count(*) orders, round(avg(total),2) avg_all, (SELECT round(avg(payment_value),2) FROM payments WHERE payment_type='voucher') voucher_row_mean FROM p;
