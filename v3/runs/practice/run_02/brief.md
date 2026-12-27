# Olist marketplace: five findings for managers

Orders run from September 2016 to August 2018. Amounts are in Brazilian reais (R$).

## 1. Late deliveries drive bad reviews

**What is happening:** 9.8% of reviewed delivered orders arrived after the estimated date. Late orders average 2.86 stars against 4.16 for on-time orders. 47% of late orders get 1 or 2 stars, against 13% of on-time orders.

**What is behind it:** Customers judge the delivery promise. Each day past the estimate costs stars, and orders 8 to 14 days late average 1.88.

**What to do:** Build realistic buffers into delivery estimates, flag orders at risk of slipping, and send delay notices before the estimated date.

## 2. Rio de Janeiro receives over a third of late deliveries

**What is happening:** 27.2% of deliveries to Rio de Janeiro are late, against 7.3% elsewhere. Rio is 12.8% of delivered orders but 35.3% of late ones (3,357 of 9,519). Its rate reached 50% in February and March 2018.

**What is behind it:** Sellers in São Paulo ship late 28.8% of the time to Rio, against 7.8% to other states. The problem sits on the route into Rio, not with one seller group. The data has no carrier fields.

**What to do:** Review carriers and last-mile handling for Rio, give Rio its own delivery estimates, and add capacity before peak months.

## 3. Almost no customer buys twice

**What is happening:** Of 96,096 unique customers, 96.9% placed one order and only 3.1% placed two or more. Repeat buyers account for 5.7% of item sales.

**What is behind it:** Nearly all revenue comes from new customers, so the marketplace depends on constant acquisition.

**What to do:** Launch a second-purchase offer in the 30 to 60 days after delivery, and track the repeat-buyer rate as a headline KPI.

## 4. Freight takes a much bigger share of price in the North and Northeast

**What is happening:** Freight equals 16.7% of item price overall. It is 26.3% in Maranhão, 24.6% in Piauí and 22.6% in Pernambuco and Paraíba, against 13.8% in São Paulo.

**What is behind it:** Likely distance from the Southeast, where most sellers sit. The data has no shipping cost or seller-to-buyer distance fields, so this is a hypothesis.

**What to do:** Test regional freight pricing or free-shipping thresholds, and recruit or stock sellers in the Northeast.

## 5. Order volume fell after March 2018

**What is happening:** March to May 2018 averaged 6,973 orders a month. June to August averaged 6,266, down 10.1%, and item sales fell 12.7%, from R$2.97M to R$2.59M.

**What is behind it:** Cancellations rose by under one point, too little to explain the drop. The data has no traffic or marketing fields, so the cause cannot be confirmed here.

**What to do:** Split the decline by state, category and seller before setting second-half targets, and review acquisition spend over the same months.

## Data used

- Nine linked tables, 99,441 orders. Activity thins after August 2018.
- The items table had 7,925 exact duplicate rows, removed (120,575 to 112,650). Left in, they would double May 2018 item sales.
- 763 freight values of R$1,000 or more (June to August 2018) were treated as errors and excluded from freight figures.
- Sales are item prices excluding freight and canceled or unavailable orders.
- "Late" means delivered after the estimated date. Finding 1 uses 9,400 late reviewed orders; Finding 2 uses 9,519 late delivered orders.
- Results are associations in observational data, not tested causes.
