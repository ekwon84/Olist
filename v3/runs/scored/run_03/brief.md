# Olist marketplace brief: five findings

Scope: 99,441 orders placed 2016-09 to 2018-10 (96,478 delivered). Item revenue R$14.59M.

## 1. Late delivery drives bad reviews
**What is happening:** 9.8% of delivered orders arrive after the estimated date. Late orders average 2.86 stars against 4.16 on time, and 46.8% of late orders get 1 or 2 stars (13.0% on time). Lateness peaked in Nov 2017 (14.1%) and Feb to Mar 2018 (17.9% to 23.0%).
**What is behind it:** The review gap follows delivery timing. Orders 8 to 14 days late average 1.88 stars. The data does not show the cause of the delays.
**What to do:** Track late share weekly with a target below 5%. Flag at-risk orders early. Set delivery estimates the network can meet.

## 2. Lateness is concentrated in a few sellers
**What is happening:** Among 211 sellers with 100+ delivered orders, the top 20 by late orders account for 38.2% of all late orders. The worst seller is late on 26.9% of orders.
**What is behind it:** Fulfilment performance varies widely by seller, so the problem is not spread evenly.
**What to do:** Publish a seller scorecard on late rate. Put sellers above a threshold on an improvement plan, with restrictions if they do not improve. Start with these 20.

## 3. Customers outside São Paulo wait more than twice as long and pay more freight
**What is happening:** Delivery takes 8.7 days on average to São Paulo customers, against 20.4 days in the North and Northeast (10,840 orders). Freight is 22.4% of order value in SP but 30% to 45% in PB, PI, AC and RN. The North and Northeast late rate is 13.6%, against 5.9% in SP.
**What is behind it:** 64.6% of item revenue comes from SP-based sellers, so orders to distant states travel further.
**What to do:** Recruit sellers or stock in the North and Northeast. Set region-specific delivery promises. Review freight pricing for high-freight states.

## 4. Revenue rests on few sellers, and few customers return
**What is happening:** The top 20% of sellers (about 620) make 82.7% of item revenue. Only 3.1% of 96,096 unique customers placed a second order.
**What is behind it:** Supply depends on a few large sellers, and buyers rarely reorder.
**What to do:** Grow mid-size sellers to reduce dependence. Test a retention programme (reorder reminders, loyalty pricing) after the first purchase.

## 5. Review scores in May and June 2018 show an unexplained shift
**What is happening:** The average score fell to 3.63 in May 2018 and 3.03 in June, against about 4.14 in other months. The 1-star share reached 35.5% in June, against 7% to 18% in other months. On-time orders show the same pattern, so lateness does not explain it.
**What is behind it:** Some 1-star reviews carry clearly positive comments: 143 in May and 271 in June, against 6 to 42 per month otherwise. Removing them only lifts June to 3.13, so a larger cause remains. Also, 10,036 reviews are dated before the recorded delivery date.
**What to do:** Audit review capture for May and June 2018 before using those months in KPI reports. Check for a survey or score-mapping change, and confirm delivery timestamps.

## Data used
Tables: orders, items, payments, reviews, customers, sellers, products, categories, and geolocation (not used). Late means delivered after the estimated date, for delivered orders. Revenue is item price, excluding freight. Sellers and categories are reported only above minimum volumes (100 orders or 500 reviews). Caveats: the positive-comment check is a keyword match and approximate. SQL is in finding1.sql to finding5.sql and other.sql.
