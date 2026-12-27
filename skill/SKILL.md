---
name: exploratory-sales-analysis
description: Workflow for open-ended sales analysis in SQL with independent review. Use when exploring sales or order data by channel, store or product, splitting price from mix, measuring like-for-like growth, or checking claims before publishing.
---

# Exploratory sales analysis with independent review

Start broad, turn each surprise into a testable question, and let a separate reviewer reject claims before they are published. The examples come from the Iowa Liquor Sales project in this repository.

## Roles

- **Owner:** sets the questions, challenges readings, runs queries if the assistant has no database access.
- **Analyst:** writes and tests the SQL.
- **Reviewer:** checks claims and never edits the work.
- **Designer and writer:** use only claims the reviewer has passed.

One person or session can hold several roles, but keep the reviewer separate from whoever wrote the query.

## Workflow

### 1. Define what a row means
- Write down what the data records and what it does not. Example: store orders from a wholesaler, not consumer purchases.
- Fix the date window. Note whether dollars are nominal.

### 2. Take a first look
- Summarize sales, volume and active stores by year and segment.
- List the largest stores or customers by name. The list is useful later for testing classification rules.
- Save the SQL, even for throwaway queries.
- Treat the result as a source of questions, not findings.

### 3. Turn each surprise into one question
- Write one question per query file, with the method and assumptions in a header comment.
- Ask what else could explain the result. Example: a rise in dollars per liter could be price, bottle size or product mix.
- Note what the data cannot answer, such as the effect of delivery apps.

### 4. Test the SQL before running it
- Build a small synthetic table with a known answer and run the query on it locally, for example in DuckDB.
- Include awkward cases: renamed stores, new and dropped items, stores with missing months.
- Then run it on the real data and export the result under the same name as the query.

### 5. Split price from mix
- Compare the same item in consecutive years to isolate price. A Tornqvist index weights items by their average sales share in the two years.
- Report the share of sales in matched items. A low share weakens the split.
- Treat mix as a residual. It includes new, dropped and relisted items and does not prove premiumization.
- Test premiumization directly: assign items to price tiers in a base year, keep the tiers fixed, and track volume share. Show items not sold in the base year separately.

### 6. Classify stores once
- Give each store one channel for all years, keyed on store number, not name.
- Put specific rules before general ones; the first match wins.
- Test the rules against every real name, not only the largest stores. Look for chains that changed name.
- If the latest name sets the channel, one missed rename affects every year.
- When testing names, look for keywords inside town names and for words shared by two channels.
- Report the unclassified share and how much of sales the check covered.

### 7. Separate expansion from like-for-like
- Define LFL explicitly. Here: stores that ordered in all 12 months of both years.
- Show store count, total volume, LFL growth and LFL coverage together.
- Do not split growth into "expansion" and "LFL" shares when coverage is low. LFL favors larger, steadier stores and excludes closing ones.
- Say that chained LFL uses a different store set each year.
- If one store is very large, show results with and without it.

### 8. Check the data
- Look for duplicate line IDs, stores with several names, and gaps at the end of the last year.
- Check that one unit means the same thing over time. A sudden jump in price per unit or per liter may be a change in how items are recorded, not a change in price.
- Compare the last months with the same months a year earlier. Flag anything unusual beside the findings it affects.

### 9. Reconcile totals
- Check that total sales and volume by year agree across queries.
- Compare store counts too. Sales can match while renamed stores are counted twice.
- If a table cannot be explained, rebuild it and stop using the old one.

### 10. Review the claims
- Give the reviewer the SQL, the results and the exact wording of each claim.
- Ask for PASS, FAIL or UNVERIFIED on each claim, with evidence and approved wording.
- Judge the number and the wording separately. A correct number can carry a wrong explanation.
- Record what the reviewer could not check, such as having no access to the source data.
- Answer a rejected claim with a direct test or drop it. Do not just soften the wording.
- Repeat the review after new queries. State which review replaces which.

### 11. Publish
- Use only approved wording, and check each number against its result file.
- Mark gaps as TODO.
- Show how review changed the conclusions, and keep the limitations next to the method.

## Lessons from this project

| What happened | Lesson |
|---|---|
| The SQL for the first channel table was not kept, so its rules could not be checked | Keep every query's SQL |
| That table counted 74 more stores in the last year than later queries | Reconcile store counts as well as sales |
| "Stop", "Quick" and "Spirit Lake" sent stores to the wrong channel | Test keyword rules on real names |
| Checking only the 500 largest names missed 71 stores renamed Maverik | Test rules on every store before publishing |
| "Premiumization explains the rise" rested on a residual | Test the explanation directly |
| A chain was blamed for a share loss that matched its size | Compare a segment's part of the loss with its part of the total |
| Mini bottles went from about $16 to $75 per recorded liter, probably because multi-packs were recorded as one bottle | Check price per unit by size and year before splitting price from mix |
| "Half expansion, half LFL" ignored incomplete coverage | Check LFL coverage before splitting growth |

## Final checklist

- [ ] Every published result has its SQL
- [ ] What a row means is stated
- [ ] Totals agree across queries
- [ ] Unclassified share and LFL coverage are shown
- [ ] Every claim has passed review
- [ ] Gaps are marked TODO
