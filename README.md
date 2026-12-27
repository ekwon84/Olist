# Olist: does an AI skill improve an AI analyst's work?

Six AI agents answer the same six questions about a Brazilian online marketplace. Three get a written workflow (a "skill") from an [earlier project](https://github.com/ekwon84/Iowa); three do not. A blind judge scores them against an answer key fixed in advance.

**Status:** practice runs done; no scored runs yet, so there are no results. Both practice runs got everything right, which suggests the test is too easy.

| Path | What it holds |
|---|---|
| `TEST_PLAN.md` | The design, scoring and decision rule |
| `test/QUESTIONS.md` | The questions, as the agents see them |
| `test/ANSWER_KEY.md`, `test/answer_key.sql` | Accepted answers and scoring rules, frozen before any run |
| `skill/SKILL.md` | The frozen skill being tested |
| `.claude/agents/test-analyst.md` | The agent used for every run |
| `test/audit_run.py` | Checks each run's log for the skill, the answer key and outside files |
| `runs/practice/` | Practice answers, SQL and notes |
| `sql/00_data_check.sql` | Checks behind the plan |

**Data:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), not included here.
