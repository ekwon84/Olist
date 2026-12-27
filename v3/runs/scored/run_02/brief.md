# Olist marketplace: five findings

Scope: orders purchased 2017-01-01 to 2018-08-31. September and October 2018 are nearly empty and excluded. Amounts are nominal R$.

## 1. Late deliveries cause most low ratings
**What is happening.** 9.9% of 96,203 delivered orders arrived after the estimated date. Late orders average 2.86 stars against 4.16 on time, and 46.8% get 1 or 2 stars against 13.0%. Late orders are 28% of low reviews. Scores fall as lateness grows (`finding1.sql`).
**What is behind it.** Lateness itself. The data has no carrier field, so it cannot show which step slips.
**What to do.** Set promises the network can meet, warn customers when an order slips, and track the late rate weekly.

## 2. Rio de Janeiro deliveries are late far more often
**What is happening.** 27.3% of 12,310 delivered orders to Rio de Janeiro (RJ) were late, against 7.3% elsewhere. RJ is 12.8% of orders and 35.3% of late orders. The gap peaked in 2018 Q1 (46.7% vs 12.5%) and narrowed by 2018 Q3 (`finding2.sql`).
**What is behind it.** Probably the destination: RJ-bound orders are late at 20% to 28% whatever state the seller is in. This is an inference; the data has no carrier field.
**What to do.** Review carriers and last-mile routes into RJ, and track the RJ late rate monthly.

## 3. Review scores collapsed in June 2018, and lateness does not explain it
**What is happening.** The 4,905 reviews created 4 to 24 June 2018 averaged 1.81 stars, with 60.9% at 1 star, against 10.5% for other reviews from April to August. 93.2% of the window's 1-star reviews were on time (`finding3.sql`).
**What is behind it.** Not known. In the window, 26.8% of 1-star comments mention the deadline ("prazo"), against 7.5% elsewhere. A change to the review form, survey or date display is possible but untested.
**What to do.** Check whether the review form, survey or date display changed in June 2018, and confirm the ratings were recorded correctly.

## 4. Almost no customers come back
**What is happening.** 3.0% of 93,358 customers with delivered orders ordered more than once. Of 13,981 customers whose first order fell in January to June 2017, 4.3% ordered again within a year (`finding4.sql`).
**What is behind it.** Not lateness: 3.5% of customers with a late first order returned, against 4.4% on time. The data does not show the cause.
**What to do.** Test a post-delivery message and a second-purchase offer against a control group.

## 5. A few sellers carry most of the revenue
**What is happening.** The top 10% of sellers (303 of 3,030) took 67.3% of item revenue, R$9.05M of R$13.45M, over 2017 to August 2018. 538 sellers (17.8%) make up 80% (`finding5.sql`).
**What is behind it.** Not known from the data.
**What to do.** Monitor the top sellers' delivery and review results, and grow the mid-tier to reduce dependence.

## Data used
- Nine tables in `olist.duckdb`; geolocation not needed.
- **Duplicate item rows:** 7,925 identical rows, all in May 2018, adding R$996,518. Removed throughout (`other.sql`).
- **Freight anomaly:** 780 items from 107 Santa Catarina sellers, June to August 2018, average R$3,094 freight against R$25 before. Likely a recording error. No finding uses freight.
- **Reviews:** 547 orders have several reviews; the latest is kept.
- **Lateness:** delivered after the estimated date. No carrier or cost data.
