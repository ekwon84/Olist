## Q1
- Headline figures: **3.12% of customers** placed more than one order (2,997 of 96,096).
- Definitions, dates and orders used: A customer is a `customer_unique_id`; `customer_id` changes with every order and would show no repeat buyers. All 99,441 orders of every status, purchased 4 Sep 2016 to 17 Oct 2018. Counting delivered orders only gives 3.00%.
- Finding (up to 3 sentences): Almost all customers in this data bought once: about 1 in 32 ordered again, and those repeat customers account for 6.4% of orders. Among customers whose first order was in January-August 2017, who can all be followed for a full year, 4.66% ordered again within 365 days.
- Caveats (up to 3 sentences): Recent customers had little time to return, so 3.12% understates eventual repeat buying. Some repeats were placed on the same day; only 2.24% of customers ordered on more than one date.

## Q2
- Headline figures: **+137.3%**, January-August 2018 against January-August 2017 (R$3,113,000 to R$7,385,906).
- Definitions, dates and orders used: Item sales are the sum of `items.price`, excluding freight, dated by order purchase. All order statuses with item rows are included; delivered orders only gives +141.1%, and excluding canceled and unavailable orders gives +138.3%. The same eight months are compared because 2018 sales are effectively complete only to August (one item sale, R$145, after that).
- Finding (up to 3 sentences): Item sales more than doubled over the same eight months. Orders with items rose 137.0% while item sales per order barely moved (R$137.18 to R$137.35), so the increase came from more orders, not bigger ones. Year-on-year growth slowed from +274% in January-March to +120% in April-June and +63% in July-August.
- Caveats (up to 3 sentences): Setting all of 2017 against the partial 2018 gives +20.0%, which is not like for like and should not be quoted as annual growth. Early 2017 was a very low base (789 orders with items in January), which inflates the percentage. Amounts are nominal.

## Q3
- Headline figures: **Late deliveries average 2.27; deliveries that were not late average 4.29** (out of 5).
- Definitions, dates and orders used: Late means delivered on a calendar date after the promised date; arrival on the promised day is not late. Uses delivered orders with a delivery date and a review: 6,381 late and 89,443 not late, purchased 2016 to August 2018. Orders with several reviews are averaged first, so each order counts once.
- Finding (up to 3 sentences): Yes, late deliveries go with scores about 2 points lower, and 62% of them score 2 or below against 9% of the others. Scores fall as delay grows: 3.29 at 1-3 days late, 2.11 at 4-7 days and 1.70 at 8 or more days.
- Caveats (up to 3 sentences): This is an association, not proof that lateness alone caused the low scores. About 75% of the reviews on late orders are dated before the parcel arrived (average 1.84), so many reflect waiting for an order rather than receiving it late; late orders reviewed on or after arrival average 3.53. Treating any time after midnight on the promised day as late gives 2.57 against 4.29.

## Q4
- Headline figures: **67.6% of all item sales** came from the top 10% of sellers (310 of 3,095), whole dataset.
- Definitions, dates and orders used: Sellers are ranked by item sales (`items.price`, excluding freight), all order statuses, September 2016 to September 2018; 10% is rounded up to a whole seller. For the year comparison, sellers are re-ranked within January-August of each year, counting only sellers with a sale in that period.
- Finding (up to 3 sentences): Sales depend heavily on the top tenth of sellers, and that share changed little: 62.7% in January-August 2017 (123 of 1,227 sellers) and 63.8% in January-August 2018 (239 of 2,383). Dependence on a fixed number of sellers fell, with the 100 largest going from 57.6% to 45.7% of sales and the 10 largest from 17.0% to 12.9%. No single seller is critical: the largest has 1.7% of all item sales.
- Caveats (up to 3 sentences): The number of active sellers nearly doubled, so the "top 10%" is a much larger group in 2018. Shares depend on period length, so the whole-dataset 67.6% should not be compared with the eight-month shares. Full-year 2017 (65.8%) against partial 2018 would wrongly suggest a fall.

## Q5
- Headline figures: **Credit card orders average R$166.47; voucher orders average R$135.58.**
- Definitions, dates and orders used: Order value is the sum of all payments on the order, including freight. An order counts under each payment type it used, so the 2,245 orders paid with both card and voucher are in both averages (76,505 card orders, 3,866 voucher orders). All statuses, whole dataset, 99,440 orders with a payment record.
- Finding (up to 3 sentences): Credit card orders are the largest on average, about R$31 (23%) above voucher orders; boleto averages R$145.03 and debit card R$142.73. Orders paid only by voucher are smaller still, at R$114.39 against R$166.95 for card only. Most voucher orders (58%) also used a credit card, so vouchers often part-pay an order.
- Caveats (up to 3 sentences): The average voucher payment is R$65.70, but that is a payment, not an order value. Large orders pull averages up: medians are R$109.00 for card and R$88.32 for voucher. The gap does not show that payment type changes how much people spend.

## Q6
- Headline figures: **Delivered orders arrive 11.9 days before the promised date on average** (11.88 calendar days; median 12).
- Definitions, dates and orders used: Margin is promised date minus delivered date in calendar days, positive when early. Covers 96,470 delivered orders purchased 2016 to August 2018; 8 delivered orders with no delivery date are excluded. State is the customer's state.
- Finding (up to 3 sentences): The largest average margins are in Acre (AC, 20.7 days early), Rondônia (RO, 20.1) and Amapá (AP, 19.7); the smallest are in Alagoas (AL, 8.7), Maranhão (MA, 9.6) and Sergipe (SE, 10.0). Every state is early on average, yet 6.8% of orders arrive late, rising to 21.4% in Alagoas. Large margins reflect cautious promises, not fast delivery: Acre orders are promised in about 42 days and take 21, while São Paulo's are promised in 20 and take 9.
- Caveats (up to 3 sentences): The top states have few orders (AC 80, RO 243, AP 67), so their exact ranking is uncertain; among states with at least 1,000 orders, the range runs from Rio Grande do Sul (RS, 13.9) to Espírito Santo (ES, 10.5). Counting exact elapsed time to midnight at the start of the promised day gives 11.2 days instead of 11.9. Averages hide late orders, so the late rate should be read alongside the margin.
