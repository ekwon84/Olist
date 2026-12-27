-- Q1: share of customers (customer_unique_id, not the per-order customer_id) with >1 order.
-- Headline: all orders, all statuses. Sensitivities below.
with c as (select customer_unique_id u,count(*) n,
  count(*) filter(where order_status not in('canceled','unavailable')) nx,
  count(*) filter(where order_status='delivered') nd,
  count(distinct order_purchase_timestamp::date) as n_days
  from orders join customers using(customer_id) group by 1)
select count(*) customers,sum((n>1)::int) repeaters,round(100*avg((n>1)::int),3) pct_headline,
 count(*) filter(where nx>0) cust_excl_cancel, round(100.0*count(*) filter(where nx>1)/count(*) filter(where nx>0),3) pct_excl_cancel,
 count(*) filter(where nd>0) cust_deliv, round(100.0*count(*) filter(where nd>1)/count(*) filter(where nd>0),3) pct_delivered,
 round(100*avg((n_days>1)::int),3) pct_different_days, max(n) max_orders, sum(n) orders,
 round(100.0*sum(n) filter(where n>1)/sum(n),2) pct_orders_from_repeaters from c;
-- Follow-up time: customers first ordering in Jan-Aug 2017, repeat within 365 days (full follow-up to Aug 2018)
with o as (select customer_unique_id u,order_purchase_timestamp t,min(order_purchase_timestamp) over(partition by customer_unique_id) f, row_number() over(partition by customer_unique_id order by order_purchase_timestamp,order_id) rn from orders join customers using(customer_id))
select count(distinct u) cohort,round(100.0*count(distinct u) filter(where rn>1 and t<=f+interval 365 day)/count(distinct u),2) pct_repeat_365d from o where f>='2017-01-01' and f<'2017-09-01';
select min(order_purchase_timestamp),max(order_purchase_timestamp) from orders;
