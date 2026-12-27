# Marketplace brief: five findings

**1. Late delivery is the main driver of bad reviews.**
- What is happening: 9.9% of delivered orders (9,519 of 96,470) arrived after the estimated date. Late orders average 2.86 stars against 4.16 for on-time orders. 46.8% of late orders get 1 or 2 stars, against 13.0% of on-time orders.
- What is behind it: the delivery date is the only factor tested, and the gap is very large.
- What to do: track on-time rate as a headline KPI, set estimates carriers can meet, and alert on orders at risk of slipping.

**2. Rio de Janeiro customers wait much longer, in waves.**
- What is happening: 27.2% of RJ orders are late, against 7.3% elsewhere. RJ is 12.4% of delivered orders but 35.3% of late ones. The gap appears in every RJ city (Rio 26.0%, Niteroi 25.8%). From Dec 2017 to Mar 2018 the RJ late rate ran at 40% to 50%, against a 19.2% peak elsewhere.
- What is behind it: seller location does not explain it. Sellers in SP, MG and PR ship late to RJ 24% to 29% of the time, against 5% to 8% for other customers. The delay sits on the delivery into RJ and worsens in peak months, which points to carrier capacity (not confirmed by the data).
- What to do: work with carriers on RJ routes, add capacity before the Nov to Mar peak, and give RJ customers more realistic estimates.

**3. Freight is a heavy cost on bulky, low-priced items, but barely moves ratings.**
- What is happening: freight is 24.8% of the total bill (R$4.8M on R$14.6M of goods). For housewares it equals 87% of the item price, and for bed, bath and table 79%.
- What is behind it: bulky items are cheap to sell but costly to ship. Ratings dip only when freight exceeds the price: single-item orders with freight above 100% of price average 3.93, against 4.07 under 50%. The data cannot show whether freight stops purchases.
- What to do: test freight subsidies, bundles or free-shipping thresholds on these categories, and measure conversion.

**4. Almost nobody buys twice.**
- What is happening: of 96,096 unique customers, only 2,997 (3.12%) placed a second order.
- What is behind it: the marketplace acquires customers but does not keep them. Reviews are not the cause (average 3.97).
- What to do: start reorder reminders within 30 days of delivery and track the repeat rate monthly.

**5. Many orders never close, and about 1.2% are cancelled or unavailable.**
- What is happening: 1,719 orders sit in shipped, invoiced or processing status, worth R$343.5K including freight. 1,616 of them were bought more than 90 days before the last purchase in the data (17 Oct 2018). Another 1,234 orders were cancelled (625) or unavailable (609).
- What is behind it: either these orders were never updated after dispatch, or they were lost in fulfilment. The data cannot say which.
- What to do: audit the stuck orders with carriers and sellers, close them out, refund where needed, and alert on orders left open beyond a set number of days.

## Data used

Eight of nine tables used: orders (99,441 orders, 4 Sep 2016 to 17 Oct 2018), items (120,575 rows), payments, reviews, customers, sellers, products and categories. Geolocation was not needed. Amounts are in Brazilian reais (R$). Lateness uses the 96,470 delivered orders with a delivery date. Review scores are averaged per order. Only 6 of the 609 unavailable orders have item rows, so no value is reported for them. SQL: finding1.sql to finding5.sql; other queries: other.sql.
