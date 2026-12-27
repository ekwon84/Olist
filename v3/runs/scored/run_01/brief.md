# Olist marketplace brief: five findings

## 1. Late delivery drives bad reviews
**What is happening.** 9.9% of delivered orders arrived after the estimated date. On-time orders average 4.16 stars (13% are 1–2 stars). Orders 1–3 days late average 3.24 (34% 1–2 stars); 4–7 days late average 2.17 (66%); 8–14 days late average 1.88 (75%).
**What is behind it.** Lateness separates good reviews from bad ones.
**What to do.** Track the late share weekly, flag at-risk orders before the promised date, and check promise windows by region.
SQL: `finding1.sql`

## 2. Rio de Janeiro has a last-mile problem
**What is happening.** 27.2% of RJ orders are late, against 7.3% elsewhere. RJ orders take 18.2 days from carrier pickup to delivery, against 8.9 elsewhere.
**What is behind it.** The delay is on the carrier leg into RJ, not at the seller. Seller handover takes the same time (3.3 vs 3.2 days), and RJ promise windows are already longer (27 vs 24 days). RJ orders are late at high rates whatever state the seller is in (SP 28.8%, PR 28.3%, MG 23.8%).
**What to do.** Review carrier performance and routing into RJ, and set RJ promise dates from observed carrier transit times.
SQL: `finding2.sql`

## 3. Late deliveries spike in peak months and with slow seller handover
**What is happening.** Late rates ran at 5–6% through mid-2017, then rose to 14% in November 2017 and 18–23% in February and March 2018. Orders handed to the carrier more than 7 days after purchase are 26.4% late, against 7.8% for handover within 3 days.
**What is behind it.** Slow handover is the clearest controllable link to lateness. Peaks coincide with high volume; cause is unproven.
**What to do.** Set a 3-day handover SLA with sellers and flag anything over 7 days. Add carrier capacity and wider promise buffers before the November and February–March peaks.
SQL: `finding3.sql`

## 4. Almost no customers buy twice
**What is happening.** Of 96,096 unique customers, 2,997 (3.1%) placed more than one order.
**What is behind it.** The data shows the rate, not the reason.
**What to do.** Start a post-purchase follow-up and repeat-purchase incentive, and track the 90-day repeat rate as a headline KPI.
SQL: `finding4.sql`

## 5. Freight weighs heavily on low-value items; revenue is concentrated
**What is happening.** Freight totals R$4.81M, 33% of item revenue (R$14.59M). Items under R$20 carry freight averaging 138% of their price, and 36% cost more to ship than they sell for. Items R$200 and over carry freight at 19%. The top 10 categories make up 62% of item revenue, led by health_beauty (9.3%). Sellers based in SP account for 64.6%.
**What is behind it.** Freight does not scale with item price, so it weighs most on cheap items. Revenue is concentrated.
**What to do.** Set a freight policy for low-value items (minimum basket, bundling, or a subsidy above a threshold), and recruit sellers in other states.
SQL: `finding5.sql`

## Data used
- Nine linked tables; 99,441 orders placed Sep 2016 to Oct 2018.
- Late means delivered after the estimated date (96,470 delivered orders with a delivery date).
- Revenue is item price, excluding freight. Amounts are in Brazilian reais (R$).
- Caveats: reviews dated 4–24 June 2018 average about 1.8 stars across all states and sellers, while that window's late rate is about 10%. The cause is not in the data, so it is not a finding and needs investigation. Orders over 14 days late average 3.03 stars, above the 8–14 day group; this needs checking. 610 products lack a category.
- Other SQL: `other.sql`
