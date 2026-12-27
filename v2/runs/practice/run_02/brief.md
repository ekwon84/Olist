# Marketplace brief: five findings

Sales growth has stalled, and late or incomplete deliveries drive much of the dissatisfaction. Figures are corrected for the data errors listed below.

## 1. Late delivery is the clearest driver of bad reviews

- **What:** 6.8% of delivered orders arrive late. Of these, 62% get a low score (1-2 stars), against 9% of on-time orders.
- **Why:** Mostly transit. Late orders spend 28 days with the carrier, against 8 for others; sellers missed the dispatch deadline on only 28% of them. Nearly half were placed in November 2017, February 2018 or March 2018. Rio de Janeiro state is late on 12.1% of orders, São Paulo state on 4.5%.
- **Action:** Review carriers on Rio routes first. Before peak months, book extra capacity and lengthen promised dates.

## 2. Sales have stopped growing

- **What:** Sales averaged R$954,000 a month in January-May 2018 and R$880,000 in June-July, down 8%.
- **Why:** Fewer orders, not smaller ones. Active sellers rose from 970 in January to 1,261 in July, but sales per seller fell from R$979 to R$710. Monthly sales from sellers who started before 2018 fell from R$885,000 to R$486,000, and new sellers did not fill the gap.
- **Action:** Ask established sellers who stopped or slowed why; the data does not say. Track sales per seller.

## 3. Customers rarely come back

- **What:** Only 3.1% of 96,096 customers ordered more than once.
- **Why:** Bad experiences do not explain it. Within 180 days, 3.2% of customers who gave 4-5 stars reordered, against 3.0% of those who gave 1-2. The product matters more: 5.1% return after buying bed and bath items, 2.2% after watches and gifts.
- **Action:** Test follow-up offers after bed and bath and furniture purchases, against a control group.

## 4. Orders with several items disappoint, even on time

- **What:** Among on-time orders, 7.5% of single-item orders get low scores. This rises to 21% for several items from one seller and 47% for several sellers.
- **Why:** Probably partial deliveries. About 55% of low-score comments on these orders use words such as "only" or "missing", against 9% for single items. The data holds one delivery date per order, so missing parcels go unseen.
- **Action:** Track each parcel, tell customers when an order will arrive in parts, and request reviews only after the last part.

## 5. Eleven sellers get twice the usual rate of bad reviews

- **What:** Eleven sellers with 100+ reviewed orders get low scores on 30% of orders, against 14% for other sellers that size. They bring in 2.7% of sales.
- **Why:** Mostly not lateness: their on-time orders also score badly. The largest, 7c67e144…, is the fifth-biggest seller (R$188,000) and makes 63% of office furniture sales. Complaints we read mention damage, missing parts and wrong items.
- **Action:** Agree a packing and quality plan with 7c67e144…. Review 1ca7077d… (61% low) and 2eb70248… (50%) now. `finding5.sql` lists all eleven.

## Data used

99,441 orders, September 2016 to October 2018, with almost none after August 2018. Sales exclude freight. Causes are inferred, not proven.

Errors we corrected, to fix at source:

- **May 2018 items** were loaded twice: sales are R$1.00 million, not R$1.99 million.
- **Reviews from 4-24 June 2018** have reversed scores: the average is 4.2, not 1.8.
- **Santa Catarina sellers' freight** from June 2018 is 100 times too high.
- **Rio delivery dates** often have day and month swapped, inflating lateness to 26%.
- **Two seller IDs** (4869f7a5…, b7c0d25e…) appear to be one business, the largest at R$229,000. Please confirm.
