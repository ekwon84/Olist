-- Q4: top 10% of sellers = ceil(10% of sellers with sales in the period), ranked by item sales in that period.
-- All statuses, price only. Year comparison uses Jan-Aug in both years.
create temp table s as select seller_id,order_purchase_timestamp t,order_status st,price from items join orders using(order_id);
create temp table p as
 select 'whole' p,seller_id,sum(price) v from s group by 2
 union all select 'whole excl canceled/unavailable',seller_id,sum(price) from s where st not in('canceled','unavailable') group by 2
 union all select '2017 Jan-Aug',seller_id,sum(price) from s where t>='2017-01-01' and t<'2017-09-01' group by 2
 union all select '2018 Jan-Aug',seller_id,sum(price) from s where t>='2018-01-01' and t<'2018-09-01' group by 2
 union all select '2017 full',seller_id,sum(price) from s where year(t)=2017 group by 2
 union all select '2018 all recorded',seller_id,sum(price) from s where year(t)=2018 group by 2;
with k as (select *,row_number() over(partition by p order by v desc,seller_id) r,count(*) over(partition by p) n from p)
select p,max(n) sellers,ceil(max(n)*0.1) top_n,round(sum(v),2) sales,round(sum(v) filter(where r<=ceil(n*0.1)),2) top_sales,
 round(100*sum(v) filter(where r<=ceil(n*0.1))/sum(v),2) top10pct_share,
 round(100*sum(v) filter(where r<=floor(n*0.1))/sum(v),2) floor_share,
 round(100*sum(v) filter(where r<=100)/sum(v),2) top100_share,
 round(100*sum(v) filter(where r<=10)/sum(v),2) top10_sellers_share, round(100*max(v)/sum(v),2) largest
from k group by p order by p;
