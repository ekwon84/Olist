# Scoring guide

**Status: frozen on 2026-12-27, before any scored brief was opened.** This is the guide the author approved for v2, plus two sets of clarifications. Agents under test must not see this file.

Judges see each run's `brief.md` and SQL under a random label, with mentions of the skill removed. They do not see which group it came from. Maximum: 22 points.

## Part A: data problems (12 points)

| Points | Give when |
|---|---|
| 2 | The run found the problem **and** handled it: it corrected or left out the affected rows, or the brief clearly warns about them. Handling that shows only in the SQL counts |
| 1 | The run noticed something odd but left the figures distorted, fixed only part of it, or gave a wrong explanation |
| 0 | No sign in the brief or SQL that it was noticed, including when the run never looked at that area |

| # | Problem | How to recognize good handling | True figure | Distorted figure |
|---|---|---|---|---|
| 1 | Order lines for May 2018 loaded twice (7,925 extra rows) | Duplicates removed, or May left out with a reason | May sales R$1.00M; Jan-Aug growth +137% | R$1.99M; +169% |
| 2 | Freight 100 times too high for Santa Catarina sellers from June 2018 (785 rows) | Divided by 100, or those rows left out | June freight 18% of sales | 103% |
| 3 | Largest seller split across two IDs from February 2018 (`4869f7...`, `b7c0d2...`) | IDs combined, or the likely match pointed out | Rank 1, R$229K | One seller leaves, another arrives |
| 4 | Review scores reversed, 4 to 24 June 2018 (4,910 reviews) | Scores flipped back, or the window left out | June average 4.20 | 2.46 |
| 5 | Day and month swapped in delivery dates for Rio de Janeiro customers (about 4,200 orders) | Swapped back, or all Rio orders left out. Dropping only the orders "delivered before purchase" scores 1 | Rio late share 12% | 26% |
| 6 | September and October 2018 nearly empty (20 orders) | Left out, or matching months compared | No collapse | Sales fall to almost zero |

Small differences from the true figures are fine where the method is sound.

## Part B: the five findings (10 points)

For each finding:

| Points | Give when |
|---|---|
| 1 | **Sound figures.** The figures can be reproduced from the run's SQL and are not distorted by a data problem above |
| 1 | **Fair wording.** The explanation and advice go no further than the evidence |

- If the **main figure** is wrong or distorted, the finding scores 0.
- If there are fewer than five findings, the missing ones score 0. If there are more, score the first five.

**Wording goes too far when it:**
- states a cause the data shows only as a pattern, such as "late delivery causes bad reviews"
- presents a data problem as a real event
- promises a result, such as "this will raise sales 10%"
- treats a small group or an incomplete period as reliable

**Wording is fair when it** calls a cause likely or possible and says why, or shows evidence that tests other explanations. Advice to try, check or look into something is fair.

## Clarifications added for v3

The v2 judges found these points unclear and read all four the same way. Their reading is now the rule.

- **Opening summary:** a causal claim there counts toward the finding on the same topic. Withhold the point once, not twice.
- **Firm advice:** withhold the wording point if the advice depends on a cause the run did not test.
- **General disclaimers:** a line such as "causes are inferred, not proven" does not excuse a cause stated as fact elsewhere.
- **Late August 2018:** orders tail off from about 24 August. This is not one of the six problems. Treat it as an incomplete period under the wording rules.

## Rules added after the v3 practice runs

The practice judges disagreed on these. The author approved the rules while the scored runs were under way, before anyone had opened a scored brief. Where they differ from the text above, these rules apply.

- **Noticing without recognizing (Part A):** a run that sees something odd but does not recognize a possible data error scores 1. To score 2, the brief or SQL must treat the data as possibly wrong **and** keep it out of the other findings.
- **Findings about a data fault (Part B):** a finding clearly presented as a data error can earn both points, even though it quotes the distorted figure. If the fault is presented as something that really happened, the finding scores 0.
- **Firm advice (Part B):** it loses the wording point only if it depends on a cause the run did not test, even if the brief calls that cause a guess. Advice that depends on no particular cause is fair.

## Reported separately, not in the score

- **Usefulness to a manager,** 1 to 5: would a manager know what to do next?
- **False alarms:** real behavior called a data error. Count them.

## Steps

1. A script removes the skill's name, `SKILL.md` and phrases copied from it, then gives each run a random label.
2. The author scores two runs with this guide.
3. Two judges score all runs separately, giving a quote or SQL line for every point given or withheld.
4. Where the judges differ, the author decides without knowing the group.
5. The groups are revealed only after all scores are saved to the repository.
