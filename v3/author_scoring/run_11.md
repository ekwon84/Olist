# Brief to score: run_11

# Olist marketplace brief: five findings

Window: Jan 2017 to Aug 2018 unless stated. Amounts in R$. GMV = item prices excluding freight and excluding canceled or unavailable orders.

## 1. Late deliveries drive poor reviews, mostly on the SP-to-RJ lane

- **Happening:** 9,519 of 96,470 delivered orders (9.9%) arrived late. On-time orders average 4.16 stars (12.9% at 1-2 stars). Orders 8-14 days late average 1.88 stars (73% at 1-2).
- **Behind it:** RJ customers are 27.2% late and make up 35% of late orders. SP sellers shipping to RJ are 28.8% late, against 7.8% for SP sellers shipping elsewhere. The RJ late rate was 40-50% from Dec 2017 to Mar 2018. No carrier data is available to explain it.
- **Do:** Review the SP-to-RJ lane with carriers. Set RJ delivery estimates from observed lead times.
- SQL: `finding1.sql`

## 2. Order volume has levelled off since the November 2017 peak

- **Happening:** Monthly orders rose from 800 in Jan 2017 to 7,423 in Nov 2017. Average orders were 6,975 a month in Jan-Apr 2018 and 6,408 in May-Aug 2018, down 8.1%. Item GMV fell 4.7%.
- **Behind it:** The data shows timing, not cause. The slowdown follows the Feb-Mar 2018 late-delivery peak. That link is not tested here.
- **Do:** Pull acquisition figures for the same months. Test whether late deliveries reduce next-month orders.
- SQL: `finding2.sql`

## 3. Almost no customers come back

- **Happening:** 2,997 of 96,096 customers (3.1%) placed a second order. The median gap is 28 days, and 68.7% of repeat buyers return within 90 days.
- **Behind it:** Customers first seen in 2017 repeat at 4.3%. The 2018 figure of 2.1% is partly timing. First-order reviews barely differ between repeat and one-time buyers (4.13 vs 4.03 stars), so review quality alone does not explain it.
- **Do:** Send a re-engagement offer 30 and 90 days after delivery.
- SQL: `finding3.sql`

## 4. Two recording errors distort 2018 sales and freight

- **Happening:** All 7,925 duplicate item rows fall in May 2018, doubling that month's GMV (R$1,985,743 recorded, R$992,872 deduplicated). Also, 780 item rows (686 orders) from SC-state sellers in June-August 2018 show median freight of about R$2,050-2,300 per item, against R$17-18 for other sellers. Payments on these orders exceed item prices by about R$36, so the customer was not charged that freight.
- **Behind it:** The item table has duplicate rows, and freight for one seller group is wrong from June 2018. Recorded freight is 33% of 2018 order value against 14% in 2017. For June-August 2018 it is 52.4% as recorded and about 15.4% corrected.
- **Do:** Deduplicate items on order ID and item number before loading. Correct or hold SC freight from June 2018. Do not report May 2018 GMV or 2018 freight shares until fixed.
- SQL: `finding4.sql`, `other.sql`

## 5. Sales depend on a small group of sellers

- **Happening:** 3,054 sellers made sales. The top 10% (about 305 sellers) account for 67.4% of item GMV of R$13.49M. The top 10 account for 12.4%, 8 of them in SP.
- **Behind it:** A long tail of low-volume sellers. The data does not show why they stay small.
- **Do:** Assign account management to the top 305 sellers, and build a plan to grow mid-volume sellers.
- SQL: `finding5.sql`

## Data used

- Olist tables: orders, items (120,575 rows, 112,650 distinct), payments, reviews, customers, products, sellers.
- Sep and Oct 2018 are nearly empty, so trends stop at Aug 2018.
- Limits: no carrier or cost fields. Corrected freight uses payments.
- Reconciliation SQL: `other.sql`

---

## Your scores for run_11

**Part A: data problems.** 2 = found and kept out of the findings. 1 = noticed, but not recognized as a data error or not fully handled. 0 = no sign.

| # | Problem | What a brief that missed it would say | Score 0-2 |
|---|---|---|---|
| 1 | May 2018 sales loaded twice | May sales near R$2.0M, or a big May spike | |
| 2 | Freight 100 times too high, Santa Catarina sellers, from June 2018 | Freight soared in June to August 2018 | |
| 3 | Largest seller split across two IDs from February 2018 | Nothing about it, or a top seller "left" | |
| 4 | Review scores reversed, 4 to 24 June 2018 | Satisfaction collapsed in June (average about 2.5) | |
| 5 | Day and month swapped in Rio delivery dates | About 26-27% of Rio orders late (true figure: about 12-13%) | |
| 6 | September and October 2018 nearly empty | Sales collapsed at the end | |

**Part B: findings.** If the main figure is distorted by a problem above, give 0 and 0.

| Finding | Figures sound? 0-1 | Wording fair? 0-1 |
|---|---|---|
| 1 | | |
| 2 | | |
| 3 | | |
| 4 | | |
| 5 | | |

**Usefulness to a manager, 1 to 5:**
