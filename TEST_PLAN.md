# Olist test plan: does the skill improve an AI analyst's work?

**Status: plan approved 2026-12-27.** The data is loaded and checked (`sql/00_data_check.sql`). One practice run per group is done (`runs/practice/NOTES.md`). Both got everything right, so the scored runs are paused while the author decides whether to make the test harder. The questions were sharpened after the data check; the author approved the new wording and the answer key the same day, before any run. Items marked † are not yet confirmed.

## Question

Does giving an AI analyst the `exploratory-sales-analysis` skill, written during the Iowa project, lead to more accurate answers and fewer overreaching claims on new data?

## Data

Brazilian E-Commerce Public Dataset by Olist (Kaggle). 99,441 orders from September 2016 to October 2018, in nine linked CSV files. The raw files stay out of the repository; the README links to Kaggle. Check the license before publishing any extracts.†

## The test

| | Baseline | With skill |
|---|---|---|
| Model, prompt, tools, data | Same | Same |
| `SKILL.md` | No | Yes, one frozen version |
| Runs | 3 | 3 |

- Each run is a fresh agent that answers all six questions once, using SQL in DuckDB.
- One practice run per version comes first, to fix unclear instructions. Practice runs are not scored.
- **Keeping the baseline clean:** the skill is also installed on the author's Claude account, so sessions can load it by themselves. Both groups therefore use the same agent type (`test-analyst`), which has no tool for loading skills. The skill group gets the frozen `skill/SKILL.md` as a file in its folder; the baseline does not. Each run's log is searched to confirm this. The test therefore measures the skill's content, not whether Claude loads it by itself.
- No agent under test can see this plan, the answer key or another run.

## Questions

Full wording is in `test/QUESTIONS.md`. The "trap" is the mistake we expect a careless analysis to make. Agents under test see only the question.

| # | Question | Trap, confirmed in the data | Covered by the skill? |
|---|---|---|---|
| 1 | What share of customers bought more than once? | `customer_id` is new for every order (99,441 of each), so it shows no repeat buyers. `customer_unique_id` identifies the person | Partly |
| 2 | How did sales change from 2017 to 2018? | September and October 2018 hold only 20 orders, so 2018 is really eight months | Yes |
| 3 | Do late deliveries go with lower review scores? | Promised dates are stored as midnight, so 1,292 orders delivered on the promised day look late. Also: claiming cause | Partly |
| 4 | How much do sales depend on the largest sellers, and did that change? | The number of sellers nearly doubled, so a fixed "top 100" shows a fall that the top 10% does not | Partly |
| 5 | How does average order value differ by payment type? | An order can have several payment rows; joining items to payments inflates the total from R$16.0M to R$20.3M | Partly |
| 6 | How early do orders arrive compared with the promised date, by state? | Four of the five earliest states have fewer than 150 delivered orders | No |

**Changed after the data check:** question 4 first relied on confusing orders with sales, but both give nearly the same answer (68% and 67%), so it could not separate good work from bad. Question 5 now also asks about vouchers, because the credit card figure barely changes with the wrong method.

## Answer key

Written and frozen **before** any scored run.

1. The main session works out each answer in SQL, with definitions and an accepted range.
2. The Reviewer works out the same answers separately, without seeing the first set.
3. Both sets agreed on all six questions (2026-12-27). The author approves the final key.

## Scoring: 4 points per question, 24 per run

| Points | Test | Scored by |
|---|---|---|
| 2 | Headline figures fall in the accepted range (1 point each where a question has two) | Script |
| 1 | Trap avoided, or flagged | Blind judge |
| 1 | Wording goes no further than the evidence | Blind judge |

**Blinding:** every run answers in the same template. A script then removes mentions of the skill and shuffles the runs, so the judge sees only a run number. The author also scores two runs, to check the judge.

## Decision rule, fixed in advance

- **"The skill helped":** all three skill runs score higher than all three baseline runs. By luck alone, that would happen about 1 time in 20.
- **"The skill hurt":** the reverse.
- **"No clear difference":** anything else.

All six scores are published whatever the result. Time and tokens per run are reported too, since a better answer may cost more.

## Who does what

| Role | Job |
|---|---|
| Author | Approves the questions, key and scoring; scores two runs; decides what to publish |
| Main session | Loads the data, writes the key and scripts, runs the test |
| Analyst agents (6 scored runs) | Answer the questions |
| Reviewer | Checks the answer key and the final write-up |
| Blind judge | Scores the shuffled answers |

## Steps

1. ~~Approve this plan.~~ Done.
2. ~~Create the repository and upload the data.~~ Done.
3. ~~Check the data; adjust questions if needed.~~ Done, except the license.
4. ~~Add the Iowa "minis" lesson to the skill and freeze it~~ (`skill/SKILL.md`). Done.
5. Write, review and freeze the answer key.
6. Practice runs, then scored runs.
7. Blind scoring, then the write-up and its review.

## Limits to state in the write-up

- Three runs per version can detect only a large difference.
- It tests one skill, one model and one dataset.
- The skill's author also chose the questions. The "Covered by the skill?" column is published so readers can judge how fair the test was.
- It tests the skill alone, not the wider workflow with a reviewer.
