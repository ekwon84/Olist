# Can a written checklist make an AI analyst better?

**Project brief, December 2026**

## The short answer

Yes, in this test. A small AI model scored 12.4 out of 22 on average when it had a written workflow (a "skill"), against 6.2 without it. The gain came with a cost: 53% more tokens and 69% more time.

## Why I tested it

AI can produce a confident sales analysis in minutes, even when the data underneath is wrong. I had built a workflow with Claude during an [earlier project](https://github.com/ekwon84/Iowa) on Iowa liquor sales. I wanted to know whether it improved the work on a different business, or only looked thorough.

## How it worked

1. **The data:** about 99,000 orders from Olist, a Brazilian online marketplace. Six errors were planted in it, such as a month of sales loaded twice.
2. **The task:** find the five things a manager most needs to know. Nothing told the agents that the data had errors.
3. **The comparison:** ten runs of the same AI model, five with the skill and five without.
4. **The scoring:** two AI judges scored every brief without knowing which group it came from. I settled their disagreements, also without knowing.

The first two versions of the test were too easy to show a difference, so I closed them and made the test harder.

## What I found

| Planted error | Without the skill | With the skill |
|---|---|---|
| A month of sales loaded twice | 1 of 5 handled it | 5 of 5 |
| Freight recorded 100 times too high | 1 of 5 | 5 of 5 |
| Last two months nearly empty | 2 of 5 | 5 of 5 |
| Largest seller split across two IDs | 0 of 5 | 0 of 5 |
| Review scores reversed for three weeks | 0 of 5 | 0 of 5 |
| Day and month swapped in delivery dates | 0 of 5 | 0 of 5 |

The skill's data checks cover the first three. The gains were there, and no brief fully handled the rest.

## What it means

- **Write the checks down.** The agents with the skill reliably caught the kinds of errors it describes.
- **Don't treat a checklist as a safety net.** Errors it left out still reached the findings.
- **Keep a person on the conclusions.** All ten briefs said late delivery causes bad reviews. None proved it, and the figures behind it were distorted.

## Limits

This was one skill, one small model and one dataset, with five runs per group. The skill and the test had the same author, and three of the six errors match the skill's checks. Scores without the skill varied a lot between runs, so "about twice as high" is a rough size.

## My role

I set the question, approved the plans and scoring rules, scored two briefs as a check, and settled the judges' disagreements. Claude agents built the test data, ran the analyses, did the judging and reviewed the write-up.

[Full result](v3/RESULTS.md) · [Test log](v3/LOG.md) · [The skill](skill/SKILL.md)
