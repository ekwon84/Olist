# Olist: does an AI skill improve an AI analyst's work?

AI agents analyze data from a Brazilian online marketplace. Some get a written workflow (a "skill") from an [earlier project](https://github.com/ekwon84/Iowa); others do not. Judges who do not know which is which score the work.

**Short on time? Read the [one-page brief](BRIEF.md).**

## Result

With the skill, a small AI model scored **about twice as high**: 12.4 of 22 points on average, against 6.2 without it (five runs each, blind judging, p = 0.016). It also used 53% more tokens.

About two thirds of the gain came from finding data problems, all of it on the three that the skill's data checks describe. The rest came from sounder findings. Neither group fully handled the other three planted problems. [Full result and limits](v3/RESULTS.md)

## Iterations

| Version | Test | Status | What it showed |
|---|---|---|---|
| [v1](v1/LOG.md) | Six fixed questions | Closed | Too easy: both practice runs got everything right, so it could not measure the skill |
| [v2](v2/LOG.md) | Open-ended brief on data with planted problems | Closed | Still too easy: practice runs without the skill averaged 84%, above the 80% limit |
| [v3](v3/LOG.md) | Same as v2, on a smaller model | Finished | **The skill helped:** 12.4 against 6.2 of 22 points |

## What is here

| Path | What it holds |
|---|---|
| `BRIEF.md` | One-page summary of the project |
| `skill/SKILL.md` | The skill being tested, frozen at one version |
| `.claude/agents/test-analyst.md` | The agent used for every run |
| `v1/` | Plan, questions, answer key, practice runs, log and conclusion |
| `v2/` | Plan, task, scoring guide, planted problems and log for the harder test |
| `v3/` | Plan, scoring guide, briefs, scores, log and [result](v3/RESULTS.md) for the smaller-model test |

**Data:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), not included here.
