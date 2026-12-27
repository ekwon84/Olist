-- Margin = promised calendar date minus delivered calendar date; positive = early.
CREATE OR REPLACE TEMP TABLE d AS
SELECT customer_state, date_diff('day', order_delivered_customer_date::DATE, order_estimated_delivery_date::DATE) days_early,
 date_diff('second', order_delivered_customer_date, order_estimated_delivery_date)/86400.0 days_early_ts,
 date_diff('day', order_purchase_timestamp::DATE, order_delivered_customer_date::DATE) actual_days,
 date_diff('day', order_purchase_timestamp::DATE, order_estimated_delivery_date::DATE) promised_days
FROM orders JOIN customers USING(customer_id) WHERE order_status='delivered' AND order_delivered_customer_date IS NOT NULL;
SELECT count(*) orders, round(avg(days_early),2) avg_days_early, round(avg(days_early_ts),2) avg_days_early_by_timestamp,
 median(days_early) median_days_early, round(100.0*count(*) FILTER (days_early<0)/count(*),2) pct_late,
 round(100.0*count(*) FILTER (days_early=0)/count(*),2) pct_on_day, round(avg(promised_days),2) promised, round(avg(actual_days),2) actual FROM d;
SELECT customer_state, count(*) orders, round(avg(days_early),2) avg_days_early, median(days_early) median_days_early,
 round(100.0*count(*) FILTER (days_early<0)/count(*),1) pct_late, round(avg(promised_days),1) promised, round(avg(actual_days),1) actual
FROM d GROUP BY 1 ORDER BY 3 DESC;
SELECT count(*) delivered_without_date FROM orders WHERE order_status='delivered' AND order_delivered_customer_date IS NULL;
