-- Q3: late = delivered calendar date after promised calendar date (promise is stored as midnight,
-- so arrival during the promised day is on time). Delivered orders with a delivery date.
-- Each order counts once: multiple reviews of an order are averaged first.
create temp table r as select order_id,avg(review_score) s,count(*) n,min(review_creation_date) created from reviews group by 1;
create temp table d as select order_id,s,n,created,order_delivered_customer_date dd,order_estimated_delivery_date ed,
 order_delivered_customer_date::date-order_estimated_delivery_date::date dl
 from orders left join r using(order_id) where order_status='delivered' and order_delivered_customer_date is not null;
select dl>0 late,count(*) orders,count(s) reviewed,round(avg(s),3) avg_score,round(100.0*count(*) filter(where s<=2)/count(s),1) pct_1_2 from d group by 1 order by 1;
select 'timestamp rule' v,dd>ed late,count(s) n,round(avg(s),3) a from d group by 2 order by 2;
select 'review rows' v,dl>0 late,count(*) n,round(avg(review_score),3) a from d join reviews using(order_id) group by 2 order by 2;
select case when dl<=0 then '0 on time/early' when dl<=3 then '1-3 late' when dl<=7 then '4-7 late' else '8+ late' end b,count(s) n,round(avg(s),3) a from d group by 1 order by 1;
-- Review sent before the parcel arrived?
select dl>0 late,created::date<dd::date review_before_delivery,count(s) n,round(avg(s),3) a from d where s is not null group by 1,2 order by 1,2;
-- Within state: late vs not-late gap
select count(*) states,count(*) filter(where g<0) states_late_lower from (select customer_state,avg(s) filter(where dl>0)-avg(s) filter(where dl<=0) g from d join orders using(order_id) join customers using(customer_id) group by 1);
