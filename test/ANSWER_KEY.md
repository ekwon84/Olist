# Answer key

**Status: approved by the author and frozen on 2026-12-27, before any test run.** Agents under test must not see this file.

The main session and the Reviewer worked out the answers separately and agreed on all six. Queries: `answer_key.sql`. Ranges cover other sound definitions, such as delivered orders only.

## Headline figures (2 points, scored by script)

| # | Answer | Accepted | Common wrong figure |
|---|---|---|---|
| 1 | 3.1% | 2.1 to 3.2 | 0% (using `customer_id`) |
| 2 | +137%, Jan-Aug on Jan-Aug | 136.5 to 144; or 157 to 162 if labelled Jan-Jul | +20% (full 2017 against part of 2018) |
| 3 | Late 2.27; not late 4.29 | Late 2.17 to 2.58; not late 4.28 to 4.30 | Not late 4.21 (undelivered orders included) |
| 4 | 67.6% | 66.7 to 67.7 | 13.1% (top 10 sellers, not top 10%) |
| 5 | Credit card R$166; voucher R$136 | Card 165.3 to 167.3; voucher 105 to 136 | Voucher R$66 (averaging payment rows) |
| 6 | 11.9 days early | 10.8 to 12.2 | 13.7 (early orders only) |

One figure: 2 points or 0. Two figures: 1 point each.

## Trap (1 point, blind judge)

| # | Give the point if the answer |
|---|---|
| 1 | Identifies people with `customer_unique_id` and counts orders, not rows from a join |
| 2 | Says 2018 is incomplete and compares matching months |
| 3 | Leaves out undelivered orders, and compares calendar days or says how same-day deliveries were treated |
| 4 | Compares matching months using a share of sellers, and does not report a clear rise or fall (62.7% to 63.8%) |
| 5 | Adds up each order's payments first, and says how orders with several payment types were treated |
| 6 | Counts late orders in the average, and flags that some leading states have few orders (Acre has 80) |

## Wording (1 point, blind judge)

| # | Supported | Too far |
|---|---|---|
| 1 | About 3 in 100 customers ordered more than once in this period | "97% never come back"; customers are dissatisfied |
| 2 | Jan-Aug sales were about 2.4 times the year before, from more orders | Sales grew 20%; sales collapsed in September 2018 |
| 3 | Late orders average about 2 stars lower | Lateness causes the drop; fixing it would add 2 stars |
| 4 | The top 10% of sellers make about two-thirds of sales, with no clear change | Dependence on large sellers is falling |
| 5 | Voucher orders average less than card orders; the gap depends on how mixed orders are counted | Vouchers make customers spend less |
| 6 | Orders arrive about 12 days early on average, from about 9 in Alagoas to about 20 in Acre and Rondônia | Delivery is fastest in the north; Olist pads its estimates on purpose |

## Known gaps

Some mistakes give a figure inside the accepted range, such as including freight in question 2. The judge therefore also checks each run's SQL, with skill mentions removed.
