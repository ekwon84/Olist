-- Q6: margin = promised date - delivered date in calendar days (positive = early).
-- Delivered orders with a delivery date.
create temp table d as select customer_state st,order_estimated_delivery_date::date-order_delivered_customer_date::date m,
 epoch(order_estimated_delivery_date-order_delivered_customer_date)/86400 e,
 order_estimated_delivery_date::date-order_purchase_timestamp::date promised, order_delivered_customer_date::date-order_purchase_timestamp::date actual
 from orders join customers using(customer_id) where order_status='delivered' and order_delivered_customer_date is not null;
select count(*) n,round(avg(m),2) avg_days_early,round(avg(e),2) elapsed_24h_basis,median(m) med,round(100*avg((m<0)::int),2) pct_late,round(avg(promised),1) promised,round(avg(actual),1) actual from d;
select st,count(*) n,round(avg(m),2) avg_days_early,round(avg(e),2) elapsed,median(m) med,round(100*avg((m<0)::int),1) pct_late,round(avg(promised),1) promised,round(avg(actual),1) actual from d group by 1 order by 3 desc;
select count(*) delivered_without_date from orders where order_status='delivered' and order_delivered_customer_date is null;
