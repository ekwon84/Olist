-- Sellers ranked by sum(price) within each period; top 10% = ceil(10% of sellers with a sale in that period).
WITH s AS (SELECT seller_id, price, order_status st, order_purchase_timestamp t FROM items JOIN orders USING(order_id)),
b AS (
 SELECT '1 whole dataset (headline)' period, seller_id, price FROM s
 UNION ALL SELECT '2 Jan-Aug 2017', seller_id, price FROM s WHERE t>='2017-01-01' AND t<'2017-09-01'
 UNION ALL SELECT '3 Jan-Aug 2018', seller_id, price FROM s WHERE t>='2018-01-01' AND t<'2018-09-01'
 UNION ALL SELECT '4 full 2017', seller_id, price FROM s WHERE year(t)=2017
 UNION ALL SELECT '5 2018 as recorded', seller_id, price FROM s WHERE year(t)=2018
 UNION ALL SELECT '6 whole dataset, delivered only', seller_id, price FROM s WHERE st='delivered'),
g AS (SELECT period, seller_id, sum(price) v FROM b GROUP BY 1,2),
k AS (SELECT *, row_number() OVER (PARTITION BY period ORDER BY v DESC, seller_id) rk, count(*) OVER (PARTITION BY period) n FROM g)
SELECT period, max(n) sellers, count(*) FILTER (rk<=ceil(n/10.0)) top10pct_sellers, round(sum(v),2) sales,
 round(100*sum(v) FILTER (rk<=ceil(n/10.0))/sum(v),2) top10pct_share,
 round(100*sum(v) FILTER (rk<=ceil(n/100.0))/sum(v),2) top1pct_share,
 round(100*sum(v) FILTER (rk<=10)/sum(v),2) top10_sellers_share,
 round(100*sum(v) FILTER (rk<=100)/sum(v),2) top100_sellers_share,
 round(100*max(v)/sum(v),2) largest_seller_share
FROM k GROUP BY 1 ORDER BY 1;
