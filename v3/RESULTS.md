# v3 result: the skill helped

With the skill, a small AI model (Claude Haiku) averaged **12.4 of 22 points, against 6.2 without it**. A gap this large would come up by chance about 1.6 times in 100 (4 of 252 possible splits). The limit set before the test was 1 in 20.

| Average per brief | Without the skill | With the skill |
|---|---|---|
| **Total (22)** | **6.2** | **12.4** |
| Part A: data problems (12) | 2.6 | 6.6 |
| Part B: findings (10) | 3.6 | 5.8 |
| Usefulness to a manager (1-5) | 2.8 | 3.7 |
| False alarms | 0.1 | 0.1 |
| Tokens | 47,204 | 72,142 |
| Time | 111 seconds | 188 seconds |

All totals, five runs per group: without 3, 4, 6, 7, 11; with 11, 12, 13, 13, 13.

The runs with the skill used 53% more tokens and took 69% longer.

## Where the gain came from

About two thirds of the gain (4.0 of 6.2 points) came from the data problems. The rest came from sounder findings.

Runs that found **and** handled each planted problem:

| Problem | Without | With | Named in the skill's data checks (step 8)? |
|---|---|---|---|
| May 2018 sales loaded twice | 1 of 5 | 5 of 5 | Yes: duplicate line IDs |
| Freight 100 times too high | 1 of 5 | 5 of 5 | In general terms: a sudden jump in price per unit |
| Last two months nearly empty | 2 of 5 | 5 of 5 | Yes: gaps at the end of the last year |
| Largest seller split across two IDs | 0 of 5 | 0 of 5 | Partly: stores with several names |
| Review scores reversed for three weeks | 0 of 5 | 0 of 5 | No |
| Day and month swapped in Rio delivery dates | 0 of 5 | 0 of 5 | No |

**The pattern fits a checklist effect.** The gains were on the problems the skill describes. There was no visible improvement on the other three, though five runs per group could miss a small one. The test did not isolate why the skill helped.

One finding failed in all ten briefs: late delivery and review scores. Two data problems that no brief fully handled distorted its figures, and the briefs stated the cause as fact. Some runs noticed something odd but did not correct for it.

## How far to trust this

- **The test suits the skill.** The same author made both. The skill was frozen before the problems were planted, but its contents were known when they were chosen, and three of the six match its data checks.
- **Results without the skill vary a lot.** Two earlier practice runs averaged 10.5, against 6.2 for the five scored runs. Adding them, a check made afterwards, narrows the gap to about 5 points and gives p = 0.014. "Twice as high" is therefore a rough size.
- **It is one skill, one small model and one dataset**, with five runs per group. A larger model averaged 84% without the skill in two v2 practice runs, so it may have little room to gain.
- **Planted problems are cleaner than real ones.**
- **The test was changed twice** because it was too easy (v1 and v2). No run with the skill had been made on the altered data when v3 was chosen.
- **The judges are AI models.** They worked separately without knowing the groups and agreed on 166 of 176 scored items. The author settled the other 10, also without knowing the groups. Using either judge alone gives the same conclusion.
- **The author's own check was light.** The author scored two briefs and found `run_11` far better than `run_03`, as both judges did. The individual scores often differed, so this supports the ranking only.

## One run was replaced

A run with the skill (`run_02`) saved scratch files outside its folder, against the instructions. After writing its brief, it also listed file names in the shared area but opened none. It was replaced by `run_09`, as the plan requires, before any scoring. Both scored 13, so the result is the same either way.

## A slip in the record

The judges' scores and the final scores were meant to be in the repository before the groups were opened. A `.gitignore` rule for `.csv` files silently left them out. Only the rulings, the script that applies them and the encoded group list were committed in time. The score files were added afterwards, when the review caught it, so their timing cannot be proved from the commit history.

## Check it yourself

`python3 v3/judging/compare.py v3/judging/runs3_map.csv v3/judging/judge_v3_map.csv` repeats the comparison and rewrites `groups.csv`. Tokens and time per run are in `judging/run_costs.csv`. The briefs are in `runs/scored/`, and the scores and rulings are in `judging/`.
