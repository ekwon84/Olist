# Olist marketplace: five findings for managers

Scope: 99,441 orders; trends read Oct 2016 to Aug 2018. Amounts in R$.

## 1. Late deliveries drive bad reviews

**What is happening:** Late orders average 2.86 stars, with 46.8% at 1 or 2. On-time orders average 4.16 (13.0% at 1 or 2). Orders 4 to 7 days late average 2.17.

**What is behind it:** Even one to three days late drops the average to 3.24. Late share peaked in Nov 2017 (14.1%) and Feb to Mar 2018 (17.9% and 23.0%).

**What to do:** Pad estimates on routes and months that run late, and warn customers about at-risk orders.

## 2. Rio de Janeiro customers are late far more often

**What is happening:** 27.2% of delivered orders to RJ customers arrived late (12,350 orders), against 5.9% for São Paulo. RJ customers are late 23% to 28% of the time whatever state the seller is in.

**What is behind it:** The problem is delivery into Rio, not particular sellers. RJ orders take 21.4 days on average, against 8.7 in SP.

**What to do:** Audit the last-mile carriers serving RJ, and set longer, realistic estimates for RJ customers until the late rate falls.

## 3. An unexplained one-star review burst in June 2018

**What is happening:** From 5 to 24 June 2018, 4,875 reviews came in, and 60.9% (2,967) are one star. Other periods run at 11.7%. June 2018 averages 2.46 stars, against 4.19 in May and 4.29 in July.

**What is behind it:** Delivery does not explain it: only 10.2% of these orders were late, against 9.5% normally. About 60% have no written message, and the burst spans 833 sellers. The data cannot show the cause.

**What to do:** Ask review and platform teams what changed between 5 and 24 June (invitations, review form, incidents). Keep June 2018 scores out of seller ratings until checked.

## 4. May to August 2018 revenue and freight figures are distorted

**What is happening:** The items table has two faults.
- May 2018: all 6,853 May orders have their item lines duplicated. Raw May GMV is R$2.30M; with one copy per line it is R$1.07M, in line with March and April.
- June to August 2018: 808 items carry freight above R$200, and 784 are whole-number amounts. Outside this period none of the 46 such items is a whole number. They make up 84.7% of freight for the three months, while median freight is about R$18.

**What is behind it:** These look like data-loading and freight-field errors. Order value rises from R$167 in April to R$276 to R$336 in May to August.

**What to do:** Do not use May 2018 GMV, or June to August 2018 order values and freight, until restated. Fix the duplication and add freight validation at source, then reconcile the 123 sellers' freight against carrier invoices.

## 5. Almost no customers come back

**What is happening:** 97.0% of 96,096 unique customers bought once. Repeat buyers (3.0%) produce 5.5% of revenue (R$1.05M of R$18.9M).

**What is behind it:** The data does not show why. Late deliveries and low scores (Finding 1) are plausible contributors, but this is untested.

**What to do:** Test whether late-delivered customers repeat less. If so, prioritise on-time delivery and offer second-order incentives to satisfied buyers.

## Data used

Nine tables from olist.duckdb. Delivery analysis uses the 96,478 delivered orders; late means delivered after the estimated date. Revenue is price plus freight. Repeat customers use customer_unique_id. Reviews are counted on distinct orders. Orders 15+ days late are mixed (1,223 one-star, 1,166 five-star). SQL: finding1.sql to finding5.sql, other.sql.
