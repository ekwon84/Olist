# Olist marketplace: five findings for managers

**1. Late deliveries are the main driver of bad reviews.**
What is happening: 9.9% of delivered orders (9,519 of 96,470) arrived after the estimated date. Late orders with a review average 2.86 stars, against 4.16 for on-time orders. 46.8% of late orders get 1 or 2 stars, against 13.0% of on-time orders.
What is behind it: customers judge us on the promised date, and a missed promise costs far more satisfaction than the delivery itself.
What to do: set realistic delivery estimates per lane, alert customers when an order slips, and track late rate per carrier and seller weekly.
SQL: finding1.sql

**2. Rio de Janeiro customers wait far longer than others.**
What is happening: 27.2% of delivered orders to RJ were late (12,350 orders), against 5.9% for SP and 5.6% for MG. RJ lateness holds whatever the seller's origin: 28.1% from SP sellers, 27.1% from PR, 22.8% from RJ sellers.
What is behind it: the RJ destination is the bottleneck. SP-to-RJ orders take 23.2 days on average, against 7.8 days for SP-to-SP, so distance alone does not explain it. The gap points to the last leg or RJ hub handling.
What to do: review the carrier and hub network serving RJ, and set RJ-specific delivery estimates until the lane improves.
SQL: finding2.sql

**3. Almost nobody buys twice.**
What is happening: of 96,096 unique customers, 93,099 (96.9%) placed exactly one order. Only 2,997 (3.1%) ordered two or more times.
What is behind it: growth has come from acquiring new customers, not from keeping them. Few customers return after their first order.
What to do: fund a post-delivery retention flow (review request, reorder prompts, recommendations) and track 90-day repeat rate as a core metric.
SQL: finding3.sql

**4. Revenue depends on Sao Paulo sellers and a few large sellers.**
What is happening: SP sellers account for 64.6% of item revenue. The top 10% of sellers (about 310 of 3,096) account for 67.4%.
What is behind it: the seller base is concentrated by region and by seller size, so one region and a small group of sellers carry most of the exposure.
What to do: recruit and onboard sellers in other states, especially the North and Northeast, and set a risk limit on dependence on the top sellers.
SQL: finding4.sql

**5. Freight is much higher outside Sao Paulo.**
What is happening: freight is 37.8% of item price for North and Northeast customers (average R$56.89 per item), against 28.5% for SP customers (average R$31.41). PB is 65.0%, PI 53.1% and GO 45.9%.
What is behind it: distance and few sellers outside the Southeast. Freight barely moves review scores (about 4.0 stars in every freight-share band), so its main cost is likely to purchase conversion and repeat buying, which we have not measured directly.
What to do: negotiate regional carrier rates, consider free-shipping thresholds or subsidies for high-freight states, and encourage sellers near high-demand states to fulfil from there.
SQL: finding5.sql

## Data used

Nine linked Olist tables: orders (99,441), items (120,575), payments (103,886), reviews (99,224), customers (99,441 IDs for 96,096 unique people), sellers (3,096), products (32,951), categories (translation) and geolocation. Amounts are in Brazilian reais (R$). Orders run from September 2016 to August 2018, with thin data in 2016 and only one order in September 2018. Late means delivered after the estimated date, for delivered orders only. Caveat: May 2018 shows a spike (2.31 items per order against about 1.15 in other months) from 180 bulk orders, 6.1% of May revenue. It is not used as a finding; check it against the source system.
