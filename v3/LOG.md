# v3 log: the same test on a smaller model

| # | Date | Step | What happened |
|---|---|---|---|
| 1 | 2026-12-27 | Start | The author closed v2 and chose the same test on a smaller model |
| 2 | 2026-12-27 | Scoring guide | Four clarifications added, matching how both v2 judges read the guide. Frozen before any v3 run |
| 3 | 2026-12-27 | Practice runs | Two Haiku runs without the skill. One kept rough queries in a folder it made outside its own; the log shows it saw no other run and no scoring guide. The prompt now tells both groups to keep scratch files in their folder |
| 4 | 2026-12-27 | Difficulty check | **Passed.** Average 48% (`runs/practice/SCORES.md`) |
| 5 | 2026-12-27 | Scored runs | Ten started together, five per group, in folders with random names |
| 6 | 2026-12-27 | Scoring rules | Three rules added on points where the practice judges disagreed. Approved by the author before any scored brief was opened |
| 7 | 2026-12-27 | Log checks | All ten used Claude Haiku. The five baseline logs show no sign of the skill, and all five skill runs read it. Nine runs followed the rules. One skill run (`60980c24`) wrote scratch files outside its folder and, after writing its brief, listed file names in the shared area. It opened none of them. Under the plan it is replaced. It is still judged blind, so the result can be reported both ways. Decided before any brief was scored |
| 8 | 2026-12-27 | Replacement run | Finished, and its log is clean |
| 9 | 2026-12-27 | Blind judging | All 11 briefs scored by two judges (`judging/scores.csv`). Judge A worked in batches 1-6 and 7-11; judge B in odd and even batches. Groups not yet compared |
| 10 | 2026-12-27 | Author's check | The author scored two unlabeled briefs before seeing any judge's scores, and ranked them the same way as both judges |
| 11 | 2026-12-27 | Rulings | The author settled the judges' 10 disagreements without knowing the groups. The rulings and the script that applies them were committed before the groups were opened. The score files were left out by a `.gitignore` rule and added afterwards |
| 12 | 2026-12-27 | Groups opened | **The skill helped:** 12.4 against 6.2 of 22, p = 0.016 |
| 13 | 2026-12-27 | Review | The Reviewer recomputed every figure and confirmed them. It found the missing score files and several overstated sentences, all fixed |

## Conclusion

The small model's average score was about twice as high with the skill. About two thirds of the gain was on data problems the skill tells it to check for. No gain was seen on the other three. Full result and limits: [`RESULTS.md`](RESULTS.md).

**For a next version:** add checks for sudden shifts in ratings and for impossible or unusual dates, then test on new problems that the skill's author has not seen.
