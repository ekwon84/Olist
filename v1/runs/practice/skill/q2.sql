-- Q2: item sales = sum(items.price), excl. freight, by purchase date.
-- 2018 is complete only to August, so headline = Jan-Aug 2018 vs Jan-Aug 2017, all statuses.
with s as (select year(order_purchase_timestamp) y,month(order_purchase_timestamp) m,order_status st,order_id,price from items join orders using(order_id) where year(order_purchase_timestamp) in(2017,2018)),
v as (select 'Jan-Aug, all statuses (headline)' v,* from s where m<=8
 union all select 'Jan-Aug, excl canceled/unavailable',* from s where m<=8 and st not in('canceled','unavailable')
 union all select 'Jan-Aug, delivered',* from s where m<=8 and st='delivered'
 union all select 'All recorded months, all statuses (NOT like for like)',* from s
 union all select 'Jan-Mar',* from s where m<=3
 union all select 'Apr-Jun',* from s where m between 4 and 6
 union all select 'Jul-Aug',* from s where m in(7,8)
 union all select 'Aug',* from s where m=8)
select v,round(sum(price) filter(where y=2017),2) s17,round(sum(price) filter(where y=2018),2) s18,
 round(100*(sum(price) filter(where y=2018)/sum(price) filter(where y=2017)-1),2) pct,
 count(distinct order_id) filter(where y=2017) o17,count(distinct order_id) filter(where y=2018) o18,
 round(100.0*(count(distinct order_id) filter(where y=2018)/count(distinct order_id) filter(where y=2017)-1),2) orders_pct,
 round(sum(price) filter(where y=2017)/count(distinct order_id) filter(where y=2017),2) per_order17,
 round(sum(price) filter(where y=2018)/count(distinct order_id) filter(where y=2018),2) per_order18
from v group by v order by v;
