# Olist marketplace: five findings for managers

Amounts in R$. Window: January 2017 to August 2018.

## 1. Order growth has stalled since spring 2018

- **What is happening:** Jan-May 2018 orders were 3.1 times Jan-May 2017 (34,732 vs 11,139). Jun-Aug 2018 averaged 6,266 orders a month, 10% below Mar-May (6,973). Item sales fell 13%, from R$989k to R$863k a month. Year-on-year growth dropped from +212% to +65%.
- **What is behind it:** The data does not show the cause. Late deliveries (finding 2) and the June review burst (finding 4) may contribute; this was not tested.
- **What to do:** Get a demand breakdown for Jun-Aug 2018 before setting 2019 targets.

## 2. Late deliveries drive low reviews

- **What is happening:** 9.9% of delivered orders (9,519) arrived late, by 35 days on average. Late orders average 2.86 stars against 4.16 on time. 46.8% of late orders got 1-2 stars, against 13.0% on time.
- **What is behind it:** The gap holds without the June 2018 review burst: 2.87 vs 4.29 stars.
- **What to do:** Set delivery estimates from actual regional transit times, notify customers of delays, and review carriers on the slowest routes.

## 3. Rio de Janeiro and the Northeast are structurally slower

- **What is happening:** 27.2% of RJ orders were late (31.4% in 2018), against 5.9% in SP. RJ is 12.8% of delivered orders but 35.3% of late ones. Northeast orders take 19.9 days, Southeast 11.8. Late rates rose in 2018 in all seven states checked.
- **What is behind it:** Seller location is not the cause: RJ customers with SP sellers were late 28.8% of the time. The gap looks like distance and routing.
- **What to do:** Route RJ and Northeast orders through closer stock or faster carriers. Set regional delivery promises.

## 4. A June 2018 burst of 1-star reviews is not a delivery problem

- **What is happening:** Reviews created 4-24 June 2018 averaged 1.78 stars, and 61.6% were 1-star. In the rest of Jan-Aug 2018 the share was 10.8%.
- **What is behind it:** Only 6.6% of the window's 1-star reviews belong to late orders, against 38.9% elsewhere. 22.8% contain praise wording, against 4.6% elsewhere. The scores look wrong, probably a recording or survey fault. The data cannot confirm this.
- **What to do:** Audit how reviews were captured for those dates. Leave the window out of satisfaction KPIs until the audit is done.

## 5. Recorded freight in June-August 2018 is inflated, but customers were not charged it

- **What is happening:** Mean freight per item rose from R$19.7 to R$134, while the median stayed near R$18. 758 items show freight above R$1,000, across 105 sellers. Recorded Jun-Aug freight is R$2.85M against about R$0.42M at the normal rate.
- **What is behind it:** For the 669 orders with such an item, payments do not include the recorded freight. Payments exceed item prices by R$36.75 on average, against R$3,577 of recorded freight. The cause is unknown.
- **What to do:** Do not use Jun-Aug 2018 freight totals for cost decisions. Ask finance to reconcile freight records for those 105 sellers.

## Data used

- Nine linked Olist tables. Sep-Oct 2018 hold only 5 orders, so the analysis ends in August 2018.
- 7,925 exact duplicate item rows were removed. Orders and payments had no duplicates.
- GMV is item price, excluding freight and canceled or unavailable orders. 775 orders have no items.
- Delivery figures use delivered orders with a delivered date. Review scores are averaged per order.
- SQL: finding1.sql to finding5.sql, other.sql.
