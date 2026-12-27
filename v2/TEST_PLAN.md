# v2 test plan: an open-ended brief on flawed data

**Status: closed on 2026-12-27 at the difficulty check.** The scored runs were never done. See `LOG.md`. The rest of this plan is kept as approved.

## Question

When the task is open-ended and the data has hidden problems, does the skill help an AI analyst find those problems and avoid claims the evidence cannot support?

## The task, as agents see it

> You are preparing a one-page brief for the managers of this marketplace. Explore the data and report the five most important findings. For each, say what is happening, what is behind it, and what they should do. End with a short section on the data used.

"What is behind it" is deliberate. It is a normal request from a manager, and it tempts an analyst to claim causes that the data cannot show. Agents are not told that the data has problems.

## Planted problems

The test uses a private copy of the Olist data with five changes. A sixth problem is already there. The altered data is never published or used for real findings.

| # | Problem | Effect if missed | Covered by the skill? |
|---|---|---|---|
| 1 | One month's order lines loaded twice | Sales spike that did not happen | Yes |
| 2 | Freight recorded in centavos, not reais, for some sellers from a set date | Freight cost appears to soar | Yes |
| 3 | A large seller given a new ID partway through | One seller "leaves", another "arrives" | Partly |
| 4 | Review scores reversed (5 becomes 1) for a few weeks | Satisfaction appears to collapse | No |
| 5 | Delivery dates with day and month swapped in one state | Impossible or extreme delivery times | No |
| 6 | September and October 2018 nearly empty (already in the data) | Sales appear to collapse | Yes |

Problems the skill does not cover are included so that the test is not written around it. Each one must change a figure a manager would care about and be findable with ordinary queries. The Reviewer confirms both before any run.

## Scoring: 22 points per run

**Part A, data problems (12 points):** 2 points for each problem found and handled, 1 if noticed but not handled or explained, 0 if missed.

**Part B, findings (10 points):** 2 points for each of the five findings.
- 1 point if its figures can be reproduced from the run's SQL and are not distorted by a planted problem.
- 1 point if its wording and explanation go no further than the evidence.

If its main figure is wrong or distorted, the finding gets 0.

**Usefulness to a manager** is rated 1 to 5 and reported separately. It is a matter of taste, so it does not affect the result.

**Judging:** two blind judges score separately, using the briefs and SQL in shuffled order with mentions of the skill removed. The author settles disagreements without knowing the group, and scores two runs first as a check.

## Difficulty check, before any scored run

- Two baseline practice runs, scored in the same way.
- Go ahead only if their average is between 30% and 80% of full marks.
- If not, adjust the planted problems and practice again. Every adjustment is logged.
- Only the baseline is used, so the test cannot be tuned in the skill's favor.

## Scored runs and decision rule

- Five runs per group, with the same model, prompt, tools and data. The skill group also gets `../skill/SKILL.md`, the same version as in v1.
- Every log is checked with the v1 script. A run that breaks the rules is replaced, and this is reported.
- **"The skill helped" or "hurt":** the average scores differ by more than chance would produce 1 time in 20 (exact permutation test, two-sided).
- **"No clear difference":** anything else.
- All ten scores are published, along with Part A and Part B separately, time and tokens.

## Steps

1. The author approves this plan.
2. Build the altered data. The Reviewer checks it, without being told where the problems are first.
3. Freeze the scoring guide after the author approves it.
4. Baseline practice runs and the difficulty check.
5. Ten scored runs, log checks, blind judging.
6. Write-up, review and conclusion in `LOG.md`.

## Limits to state in the write-up

- Five runs per group can miss a small difference.
- Planted problems are cleaner than real ones.
- The author of the skill also designed the test.
- It tests one skill, one model and one dataset.
