# Marketplace brief: five findings

Trends use Jan 2017 to Aug 2018. Amounts in R$.

## 1. Order volume has slipped since Q1 2018, outside São Paulo

**What is happening:** Orders averaged 7,069 a month in Q1 2018 and 6,324 in Jun–Aug 2018, down 10.5%. São Paulo was flat (2,931 to 2,934). The rest of Brazil fell 18.1%, led by Rio Grande do Sul (-20.5%), Rio de Janeiro (-20.0%) and Minas Gerais (-18.2%). Jan–Aug orders are still up 135% on 2017.

**What is behind it:** No cause is shown. Delivery is not the explanation: late deliveries outside São Paulo fell from 23.0% to 5.9%.

**What to do:** Compare seller count and listings in these states before adding growth spend.

## 2. Late deliveries drive low ratings

**What is happening:** 9.9% of delivered orders arrived after the estimated date. Late orders averaged 2.86 stars against 4.16 on time. 47% of late orders scored 1 or 2 stars, against 13% on time. Orders 4 to 14 days late scored worst.

**What is behind it:** Lateness itself. Outside São Paulo, 23.0% of deliveries were late in Q1 2018, against 5.9% in Jun–Aug. Orders more than 30 days late averaged 3.46, which this data cannot explain.

**What to do:** Set delivery estimates by route. Contact buyers when an order is three or more days late.

## 3. Almost no customers come back

**What is happening:** 2,997 of 96,096 customers (3.1%) ordered more than once. The 2017 first-time cohort repeated at 4.3%.

**What is behind it:** The data has no reasons (price, product, experience). Growth depends on new customers.

**What to do:** Test a follow-up offer to first-time buyers after delivery. Measure 90-day repeat rate by acquisition channel.

## 4. Distant buyers pay far more freight

**What is happening:** Freight equals 13.5% of item value in São Paulo, 16.3% in Rio de Janeiro and 25.7% in Maranhão. Items shipped from another state carry freight of 17.8% of value, against 12.7% within a state. 65% of items cross state lines.

**What is behind it:** Distance from sellers. 71.4% of items are sold by the 59.8% of sellers based in São Paulo.

**What to do:** Recruit sellers in the North and Northeast, and show estimated freight before checkout. This finding excludes Jun–Aug 2018 (see finding 5).

## 5. Two data faults in the items table change the totals

**What is happening:** 7,925 item rows are exact copies, all in May 2018, doubling May item value to R$1.99M (R$0.997M once removed). Over Jan 2017 to Aug 2018, raw item value is R$14.54M against R$13.54M de-duplicated. In Jun–Aug 2018, 1,575 of 21,418 items have freight above item price (median freight R$232.69 against R$18.24 for other items), about R$2.42M above a 20%-of-price benchmark.

**What is behind it:** The data does not explain either fault. The duplicates look like a loading error; the freight values look like a unit or entry error, but this cannot be confirmed.

**What to do:** Do not report May 2018 values or Jun–Aug 2018 freight until the source is checked. Remove duplicates on order_id and order_item_id.

## Data used

- All nine tables. September and October 2018 hold 20 orders, so trends stop at August 2018.
- 7,925 exact duplicate item rows removed; 112,650 distinct items remain.
- Reviews averaged per order. Repeat rate uses customer_unique_id.
- 1,729 orders still in shipped, invoiced, processing, created or approved status are excluded from delivery results.
- Not in the data: marketing, seller history, reasons for ratings.
