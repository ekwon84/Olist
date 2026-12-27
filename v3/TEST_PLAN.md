# v3 test plan: the same test on a smaller model

**Status: finished on 2026-12-27.** The result is in `RESULTS.md`.

## Question

Can a written workflow help a smaller, cheaper AI model do better analysis?

## What changes from v2

| | v2 | v3 |
|---|---|---|
| Model for the agents under test | The session's default, a large model | Claude Haiku, for both groups |
| Scoring guide | As approved | Same, plus four clarifications taken from how the v2 judges read it |

Everything else is the same as in `../v2/TEST_PLAN.md`: the altered data, the task, the prompt, the agent type, the frozen skill, 22 points, two blind judges and the decision rule. The judges stay on the large model.

## Order of work

1. Two practice runs without the skill, scored by two judges.
2. Go ahead only if their average is between 30% and 80% of full marks. If not, stop and ask the author.
3. Five scored runs per group.
4. Log checks, blind judging, and two runs scored by the author.
5. Reveal the groups, then write up.

## Limits to state in the write-up

- The v2 limits still apply.
- v3 was chosen after seeing v2's practice results. No run with the skill had been done on the altered data at that point, so the choice could not favor the skill's results.
- A result for a smaller model may not hold for a larger one.
