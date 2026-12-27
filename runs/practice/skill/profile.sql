-- Data profile: schema, keys, dates, statuses, gaps
select table_name, string_agg(column_name||':'||data_type, ' ' order by ordinal_position) c from information_schema.columns group by 1;
select 'cust' t,count(*) n,count(distinct customer_id) k,count(distinct customer_unique_id) k2 from customers
union all select 'orders',count(*),count(distinct order_id),count(distinct customer_id) from orders
union all select 'items',count(*),count(distinct (order_id,order_item_id)),count(distinct order_id) from items
union all select 'pay',count(*),count(distinct (order_id,payment_sequential)),count(distinct order_id) from payments
union all select 'rev',count(*),count(distinct review_id),count(distinct order_id) from reviews
union all select 'sellers',count(*),count(distinct seller_id),0 from sellers;
select date_trunc('month',o.order_purchase_timestamp::timestamp) m,count(distinct o.order_id) orders,count(distinct i.order_id) with_items,round(sum(price),2) sales,round(sum(price) filter(where order_status='delivered'),2) deliv, max(o.order_purchase_timestamp) last from orders o left join items i using(order_id) group by 1 order by 1;
select order_status,count(*),count(order_delivered_customer_date) dd, count(order_estimated_delivery_date) ed from orders group by 1;
select payment_type,count(*),count(distinct order_id),sum(payment_value::double),count(*) filter(where payment_value::double=0) z from payments group by 1;
select min(price::double),max(price::double),sum(price::double),count(*) filter(where price is null) from items;
select count(*) items_no_order from items anti join orders using(order_id);
select count(*) orders_no_cust from orders anti join customers using(customer_id);
select order_id from orders anti join payments using(order_id);
select min(order_estimated_delivery_date),min(order_delivered_customer_date),max(order_delivered_customer_date) from orders;
select review_score,count(*) from reviews group by 1 order by 1;
