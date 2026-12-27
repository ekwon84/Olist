# Olist marketplace: five findings for managers

**1. Late deliveries drive most of the bad reviews.**
- What is happening: 9.87% of 96,470 delivered orders arrived after the estimated date, on average 34.7 days late. Late orders average 2.86 stars against 4.16 on time. 46.8% of late orders get 1–2 stars (on time: 13.0%); 29.2% get 5 stars (on time: 59.5%).
- What is behind it: missed estimates, which customers feel directly in their score.
- What to do: track on-time rate against the estimate weekly. Alert buyers when an order passes its date. Tighten estimates on the slowest lanes (finding 2).

**2. Delivery failures concentrate on the SP-to-RJ lane and Rio de Janeiro.**
- What is happening: Rio de Janeiro customers are 12.8% of orders, but 27.2% are late, with 21.4 days average delivery against 8.7 for São Paulo. SP sellers shipping to RJ: 8,188 orders, 28.1% late, 23.2 days. SP-to-SP: 6.0% late. Alagoas (23.9%), Maranhão (19.7%) and Bahia (14.0%) also run high.
- What is behind it: distance and transit time. RJ's late rate was about 50% in Feb–Mar 2018 and fell to 15–16% in Jun–Aug 2018. It has eased but not closed.
- What to do: review carrier capacity and hand-offs on SP-to-RJ. Set lane-specific estimates. Test closer stock or sellers for Rio and the North/Northeast.

**3. Order volume has stopped growing in 2018.**
- What is happening: monthly orders rose from 787 in January 2017 to a peak of 7,423 in November 2017. They averaged 6,993 a month in Jan–Mar 2018 and 6,266 in Jun–Aug 2018, a 10.4% fall.
- What is behind it: the data does not show the cause. Retention is weak (finding 4), so growth depended on new buyers, and there are no marketing figures here.
- What to do: review acquisition spend and channels against the 2017 peak. Set a monthly order target against the Q1 2018 level.

**4. Almost no customers come back.**
- What is happening: of 94,990 unique customers with a valid order, 96.96% ordered once, 2.79% twice and 0.25% three or more times. The repeat rate is 3.04%.
- What is behind it: no retention programme is visible in the data. We did not test whether late deliveries reduce repeat purchase, so that link is a hypothesis.
- What to do: offer a second-purchase incentive to first-time buyers and measure repeat within 90 days.

**5. Two data problems distort 2018 revenue and freight.**
- What is happening: in May 2018 every item row appears twice (15,850 rows, 7,925 unique). Item revenue is R$1,993,035 raw against R$996,518 de-duplicated, so May is overstated by half. In Jun–Aug 2018, 758 item rows from SC sellers carry freight above R$1,000 each (R$2.39m in total). Freight there is 102.8–118.6% of item price, against 18.7% for other rows.
- What is behind it: most likely a duplicate load and a freight entry or unit error in the source system. The data cannot confirm this.
- What to do: remove the duplicate May rows before reporting. Audit and recalculate SC freight for June to August 2018. Do not use these months for freight-cost or margin decisions until fixed.

## Data used

- Nine tables: orders (99,441), customers, items (120,575), payments, reviews, products, sellers, geolocation and category translation.
- Purchases run from September 2016 to October 2018. Results focus on January 2017 to August 2018.
- Volume and revenue exclude canceled and unavailable orders. Amounts are in R$. Late means delivered after the estimated date.
- SQL: finding1.sql to finding5.sql; exploratory queries in other.sql.
