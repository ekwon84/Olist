# v2 log: open-ended brief on flawed data

| # | Date | Step | What happened |
|---|---|---|---|
| 1 | 2026-12-27 | Plan | Approved by the author |
| 2 | 2026-12-27 | Altered data | Five problems planted with `sql/plant_problems.sql`. Each one visibly distorts a figure a manager would use |
| 3 | 2026-12-27 | Blind check | The Reviewer was asked for a routine data-quality check and not told that anything was planted. It found all five and rated May sales obvious, freight and reviews obvious in a monthly summary but needing work to explain, Rio dates a targeted check, and the split seller easy to miss |
| 4 | 2026-12-27 | Scoring guide | Approved by the author and frozen before any run |
| 5 | 2026-12-27 | Practice runs | Two runs without the skill. Logs clean: no sign of the skill, the guide or outside files |
| 6 | 2026-12-27 | Practice scoring | Two judges agreed on every score: 17 and 20 of 22, an average of 84% (`runs/practice/SCORES.md`) |
| 7 | 2026-12-27 | Difficulty check | **Failed.** 84% is above the 80% limit, so the scored runs were not started |
| 8 | 2026-12-27 | Closed | The author closed v2 and moved to v3, the same test on a smaller model |

## Conclusion

**The test was too easy for this model, and it does not tell us whether the skill helps.**

- Without the skill, and without being told to look, the agents found 9 of the 10 planted errors across the two runs. Checking data is something this model already does well.
- Its weak spot is wording: half of the fair-wording points were lost, mostly for treating patterns as causes.
- This still says nothing about whether the skill helps, because no run with the skill was done. Both practice runs were without it, and the 3-point gap between them is ordinary variation.
