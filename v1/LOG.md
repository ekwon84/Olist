# v1 log: six fixed questions

**Dates:** 2026-12-27. **Outcome:** closed after the practice runs. The test was too easy to measure the skill.

## Steps

| # | Step | What happened |
|---|---|---|
| 1 | Plan | Six questions, three runs with the skill and three without, blind scoring. Approved by the author |
| 2 | Data check | Nine tables loaded. Two planned traps gave nearly the same number either way, so questions 4 and 5 were changed |
| 3 | Leak found | The skill was also installed on the author's Claude account and could have reached the baseline. Both groups were moved to an agent type that cannot load skills |
| 4 | Answer key | The main session and the Reviewer worked separately and agreed on all six. Approved and frozen before any run |
| 5 | Set-up problems | A script error first put all runs in one folder; it was rebuilt before anything ran. The new agent type loaded only after the author sent another message |
| 6 | Practice runs | One per group. Logs confirmed that the baseline never saw the skill and neither agent left its folder |
| 7 | Stop | Both runs got everything right, so the scored runs were not started |

## Results

| | Baseline | With skill |
|---|---|---|
| Headline figures in range | 6 of 6 | 6 of 6 |
| Traps avoided or flagged | 6 of 6 | 6 of 6 |
| Tool calls | 4 | 5 |
| Tokens | 26,921 | 27,927 |
| Time | 75 s | 73 s |

These are unblinded checks by the main session on one run per group, not scores.

## Conclusion

- **v1 cannot say whether the skill helps.** With the baseline already at the top, there was no room to improve. This is a result about the test, not about the skill.
- **Likely causes:** the answer format asked for definitions and caveats, which prompts the habits the skill teaches. The questions also named the exact figures wanted, while the skill is about exploring. The dataset is widely published, so the model may already know its quirks.
- **What worked:** checking traps against the data, a second set of answers, the log check, and practicing before scoring.

## What v2 changes

| Problem in v1 | Change in v2 |
|---|---|
| Baseline at full marks | Baseline practice runs must land in a set range before any scored run |
| Questions pointed to the answer | One open-ended brief |
| Format prompted good habits | No request for definitions or caveats |
| Famous dataset | Data problems planted in a private copy |
| Three runs per group | Five runs per group |
