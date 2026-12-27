# Judging record

| File | What it holds |
|---|---|
| `scores.csv` | Both judges' scores for all 11 briefs |
| `rulings.md` | How the author settled the 10 disagreements |
| `final_scores.csv` | Final scores, made by `finalize.py` |
| `groups.csv` | Which brief came from which group |
| `runs3_map.csv`, `judge_v3_map.csv` | The original group and label lists |
| `compare.py` | The comparison and the chance test |
| `sealed_groups.txt` | The encoded group list, committed before the groups were opened |
| `run_costs.csv` | Tokens and time per run |

The rulings, `finalize.py` and the encoded group list were committed before the groups were opened. The score files were meant to be, but a `.gitignore` rule left them out, and they were added afterwards.
