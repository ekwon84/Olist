# Olist marketplace: five findings for managers

Window: orders placed January 2017 to August 2018. Revenue is item price in R$. Valid orders exclude canceled and unavailable orders.

## 1. Late deliveries drive most low reviews
**What is happening.** 9,351 of 95,824 delivered orders (9.8%) arrived after the estimated date. Late orders average 2.86 stars against 4.16 on time, and 47% of late orders get 1 or 2 stars. Late share peaked at 23% in March 2018.
**What is behind it.** Timing, not the product, drives the drop. Late share rises in peak months. Orders more than 14 days late average 3.03 stars, which we have not explained.
**What to do.** Set delivery promises from realistic regional lead times. Contact customers whose orders are at risk of slipping more than 7 days. Track late share monthly.

## 2. Freight spikes in June to August 2018, inflating GMV
**What is happening.** 759 item rows carry freight above R$1,000, across 105 sellers. In valid orders for June to August 2018, these rows make up R$2.39M of R$2.85M freight (84%). Average freight per item rises from about R$19 to R$126-148.
**What is behind it.** Probably a recording error on a small set of seller rows, such as values in the wrong unit.
**What to do.** Do not use June to August 2018 freight or GMV until the rows are checked. June GMV reads R$1.75M against R$0.86M of item revenue. Have finance and the sellers confirm the values, and add an ingestion check for freight far above item price.

## 3. Almost no customers come back
**What is happening.** Of 94,990 customers with valid orders, 96.96% ordered once. Of customers whose first order was in 2017 (43,029), only 4.23% ordered again.
**What is behind it.** The data does not show why customers do not return.
**What to do.** Test retention actions, such as follow-up messages or category offers, against a control group.

## 4. The Southeast carries most revenue; the North and Northeast are slower and costlier
**What is happening.** Average delivery is 11.7 days in the Southeast, 19.8 in the Northeast and 22.5 in the North. Average freight is R$17.38, R$32.06 and R$36.82. Sellers in São Paulo hold 64.4% of item revenue. Rio de Janeiro has the highest late share of any state with at least 300 orders (27.2%).
**What is behind it.** Distance from sellers likely drives delivery time and freight. The data does not show why Rio is late so often.
**What to do.** Recruit sellers or stock in the Northeast and North, and review freight pricing there. Investigate Rio's delivery process.

## 5. A small group of sellers carries most revenue
**What is happening.** Of 3,030 sellers with sales, the top 10% (about 303) hold 67.3% of item revenue, and the top 1% (about 31) hold 25.8%. The 1,622 sellers under R$1k hold 4.0%.
**What is behind it.** Most top sellers are in São Paulo. The data does not show what holds back smaller sellers.
**What to do.** Assign account managers to the top sellers and plan for losing one, such as backup listings. Help mid-sized sellers (1,118 at R$1k to R$10k) grow.

## Data used
Nine linked tables, orders from 2016-09-04 to 2018-10-17. Analysis uses January 2017 to August 2018, since 2016 and late 2018 have very few orders. The items table has 7,925 exact duplicate rows, removed (120,575 to 112,650). Reviews are averaged per order. Freight averages in findings 2 and 4 exclude rows above R$1,000. SQL: finding1.sql to finding5.sql; other checks in other.sql.
