## Q1
- Headline figures: 3.12% of customers (2,997 of 96,096) placed more than one order.
- Definitions, dates and orders used: A customer is a `customer_unique_id`, because `customer_id` is new for every order. All 99,441 orders of every status, purchased 4 Sep 2016 to 17 Oct 2018.
- Finding (up to 3 sentences): Repeat buying is rare: about 97 in 100 customers ordered only once. Among the 22,317 customers whose first order was in January-August 2017, 4.66% ordered again within 365 days, so the rate stays low even with a full year of follow-up.
- Caveats (up to 3 sentences): Customers who joined late in the period had little time to return, which pulls the headline down. Excluding canceled and unavailable orders gives 3.04%, and delivered orders only gives 3.00%. Some repeats are several orders on one day: only 2.24% of customers ordered on more than one date.

## Q2
- Headline figures: +137.3%, January-August 2018 against January-August 2017 (R$3,113,000 to R$7,385,906).
- Definitions, dates and orders used: Item sales are the sum of `items.price`, without freight, dated by order purchase date. All order statuses with item records. The same eight months are compared because 2018 sales are effectively complete only to 29 August; after that there is one item order (R$145).
- Finding (up to 3 sentences): Item sales more than doubled on a like-for-like basis. The growth came from order volume (+137.0%), while item sales per order were flat (R$137.18 to R$137.35). Growth slowed through 2018, from +177% in April to +49% in August.
- Caveats (up to 3 sentences): Comparing the years as recorded gives +20.0% (R$6,155,807 to R$7,386,051), which is misleading because it sets 12 months of 2017 against about eight of 2018. Early 2017 was a very small base, which inflates the growth rate. Excluding canceled and unavailable orders gives +138.3%, and delivered orders only gives +141.1%.

## Q3
- Headline figures: 2.27 average score for late deliveries; 4.29 for deliveries that were not late.
- Definitions, dates and orders used: Late means the delivery date is after the promised date; arrival on the promised day is not late. Orders with status delivered and a delivery date, purchased September 2016 to August 2018, with at least one review (6,381 late, 89,443 not late). Orders with several reviews count once, at their average score.
- Finding (up to 3 sentences): Yes, late deliveries score about two points lower, and 62% of them score 1 or 2 against 9% of the others. Scores fall as delay grows: 3.29 at 1-3 days late, 2.11 at 4-7 days, and about 1.7 beyond a week. The late score is lower in 26 of 27 states.
- Caveats (up to 3 sentences): This is an association and does not prove that lateness causes the low scores. For 74.5% of reviewed late orders the review was sent out before the parcel arrived, so many scores reflect waiting rather than the received product; where the review was sent on or after the delivery date, the late average is 3.53 against 4.29. Counting arrivals on the promised day as late would raise the late average to 2.57.

## Q4
- Headline figures: 67.6% of all item sales came from the top 10% of sellers (310 of 3,095).
- Definitions, dates and orders used: Sellers are ranked by the sum of `items.price`, without freight, across all order statuses and all dates (September 2016 to September 2018). For the yearly comparison, sellers are re-ranked within January-August of each year, among sellers with a sale in those months; the top 10% is rounded up to a whole seller.
- Finding (up to 3 sentences): Sales depend heavily on the top tenth of sellers, and that barely changed: 62.7% in January-August 2017 (123 of 1,227 sellers) and 63.8% in January-August 2018 (239 of 2,383). Dependence on a fixed number of sellers fell as the seller base nearly doubled, with the top 100 going from 57.6% to 45.7%. No single seller is critical: the largest has 1.7% of all item sales.
- Caveats (up to 3 sentences): The whole-dataset share is not comparable with the eight-month shares, because sellers active for longer build up larger totals. Full-year 2017 gives 65.8%, so comparing it with part-year 2018 would wrongly suggest a fall. Delivered orders only gives 67.1% for the whole dataset.

## Q5
- Headline figures: R$166.95 average for credit card orders; R$114.39 for voucher orders.
- Definitions, dates and orders used: Order value is the sum of all payment rows for the order, freight included. Groups are orders paid with that type only: 74,259 credit card and 1,621 voucher. All statuses and all dates, September 2016 to October 2018.
- Finding (up to 3 sentences): Credit card orders are the largest on average, about 46% above voucher-only orders, with boleto at R$145.03 and debit card at R$142.72. Orders that combine a card and vouchers (2,245) average R$150.88. Medians are much lower but put credit card first and voucher last as well (R$109.35 and R$71.63).
- Caveats (up to 3 sentences): If any order using the type is counted, the averages are R$166.47 for credit card (76,505 orders) and R$135.58 for voucher (3,866), so the voucher figure depends on how mixed orders are treated. Averaging voucher payment rows gives R$65.70, which is not an order value because one order can use several vouchers. For delivered orders only, the headline figures are R$165.86 and R$105.14.

## Q6
- Headline figures: 11.9 days before the promised date, on average, across all delivered orders.
- Definitions, dates and orders used: Margin is the promised date minus the delivery date in calendar days; positive means early. 96,470 orders with status delivered and a delivery date, purchased September 2016 to August 2018; 8 delivered orders without a date are excluded. State is the customer's state.
- Finding (up to 3 sentences): Orders usually arrive well ahead of the promise (24.4 days promised, 12.5 taken), yet 6.8% are late. The largest margins are in Acre (20.7 days), Rondonia (20.1) and Amapa (19.7); the smallest are in Alagoas (8.7), Maranhao (9.6) and Sergipe (10.0). Alagoas also has the highest late rate, 21.4%, so its promised dates or delivery service deserve review first.
- Caveats (up to 3 sentences): The top three states are small (80, 243 and 67 orders); among states with at least 1,000 orders, Rio Grande do Sul is largest (13.9) and Espirito Santo smallest (10.5). A large margin reflects a cautious promise, not fast delivery: Acre orders take 21.0 days on average against 8.7 in Sao Paulo. Using exact timestamps, with the promise falling at midnight at the start of the day, gives 11.2 days.
