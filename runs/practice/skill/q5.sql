-- Q5: order value = sum of all payment rows of the order (includes freight).
-- Headline: orders with at least one payment of that type; mixed orders count in each type used.
create temp table o as select order_id,sum(payment_value) v,count(distinct payment_type) k,
 bool_or(payment_type='credit_card') cc,bool_or(payment_type='voucher') vo from payments group by 1;
select payment_type,count(*) orders,round(avg(v),2) avg_any_use,round(median(v),2) median_any,
 count(*) filter(where k=1) only_orders,round(avg(v) filter(where k=1),2) avg_only_type,round(median(v) filter(where k=1),2) median_only
 from (select distinct order_id,payment_type from payments) join o using(order_id) group by 1 order by 2 desc;
select cc,vo,count(*) n,round(avg(v),2) a from o where k>1 group by 1,2;
select payment_type,round(avg(payment_value),2) avg_payment_row_not_order_value from payments group by 1;
select count(*) orders,round(avg(v),2) overall,round(sum(v),2) total from o;
-- voucher share of order value in mixed orders
select round(100*sum(payment_value) filter(where payment_type='voucher')/sum(payment_value),1) voucher_pct from payments join o using(order_id) where vo and k>1;
-- delivered only
select payment_type,count(*) n,round(avg(v),2) a_delivered from (select distinct order_id,payment_type from payments) join o using(order_id) join orders using(order_id) where order_status='delivered' group by 1;
