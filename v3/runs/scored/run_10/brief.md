# Olist marketplace: five findings

## 1. Late deliveries drive most bad reviews
**What is happening:** 9.9% of delivered orders (9,519 of 96,470) arrived after the estimated date, a median of 8 days late. Late orders average 2.86 review score (on time: 4.16). 46.0% of late orders get 1-2 stars, against 12.9% on time. The late share peaked at 23.0% in March 2018.
**What is behind it:** the carrier leg. Median carrier-to-customer time is 28.4 days for late orders and 6.8 days on time. Seller handling is slightly slower (2.8 vs 1.8 days).
**What to do:** set a service target for the carrier leg, review carriers monthly, and contact customers when an order passes its estimate.
SQL: finding1.sql

## 2. Customers outside Sao Paulo wait much longer
**What is happening:** SP customers receive orders in 8.7 days on average, with 5.9% late. RJ/MG/ES has 26.6% of orders but 44.5% of late orders. North/Northeast takes 20.4 days on average. RJ is the worst state: 27.2% late, 21.4 days.
**What is behind it:** seller location does not explain it. Late rates by seller state (states with over 1,000 orders) range from 5.8% to 11.9%. By customer region they range from 5.9% to 16.5%, and RJ alone is 27.2%. The data has no distance or carrier field, so the regional cause is unconfirmed.
**What to do:** set delivery estimates by region so the promise matches real transit time. Review carrier performance on the RJ and North/Northeast lanes first.
SQL: finding2.sql

## 3. Freight takes a third of low-price orders
**What is happening:** for items under R$50, freight is 32.0% of the total paid (R$571,807 on R$1.21M of item value). For items of R$200 or more it is 7.1%.
**What is behind it:** freight charges do not scale with price. Median freight stayed near R$16 from 2017 to early 2018, so it weighs most on cheap items.
**What to do:** test a free-shipping threshold or minimum basket, bundle small items, and cap freight on low-price listings.
SQL: finding3.sql

## 4. Almost no customers come back
**What is happening:** 93,099 of 96,096 unique customers (96.9%) placed one order. Only 2,997 ordered more than once; the most active placed 17.
**What is behind it:** the data does not show why.
**What to do:** set a 90-day repeat-purchase target, test a second-order offer on a sample of recent buyers, and report customers by customer_unique_id, not customer_id.
SQL: finding4.sql

## 5. Order volume fell back in mid-2018
**What is happening:** orders averaged 6,975 a month in January-April 2018 and 6,266 in June-August (down 10.2%). Merchandise value per order held at R$126-146, so the drop is in volume.
**What is behind it:** not established. The late-delivery peak in February-March 2018 does not match the June-August drop, when late rates were low.
**What to do:** check sellers, listings and marketing spend for May-June 2018 before setting targets. Track monthly orders against the 6,000-7,000 range.
SQL: finding5.sql

## Data used
- Nine tables: orders (99,441), items, payments, reviews, customers, products, sellers, geolocation, categories. Amounts in R$.
- Order dates run from 4 Sep 2016 to 17 Oct 2018. Trends use Jan 2017 to Aug 2018, as sparse months are excluded.
- **Duplicate item rows:** 7,925 items are exact copies, all in May 2018. Raw May 2018 item value is R$1.99M; R$1.00M after removal. Removed everywhere.
- **Freight outliers:** 780 items have freight above R$500 (R$2.43M), all from June to August 2018. They are implausible for single items. Finding 3 excludes them; the source is not corrected.
- Orders with no delivery date (2,965) are left out of finding 1.
