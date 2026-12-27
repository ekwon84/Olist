# Olist: does an AI skill improve an AI analyst's work?

Six AI agents answer the same six questions about a Brazilian online marketplace. Three get a written workflow (a "skill") from an [earlier project](https://github.com/ekwon84/Iowa); three do not. A blind judge scores them against an answer key fixed in advance.

**Status:** set-up. No test agent has run yet, so there are no results.

| Path | What it holds |
|---|---|
| `TEST_PLAN.md` | The design, scoring and decision rule |
| `test/QUESTIONS.md` | The questions, as the agents see them |
| `test/ANSWER_KEY.md`, `test/answer_key.sql` | Accepted answers and scoring rules, frozen before any run |
| `skill/SKILL.md` | The frozen skill being tested |
| `.claude/agents/test-analyst.md` | The agent used for every run |
| `sql/00_data_check.sql` | Checks behind the plan |

**Data:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), not included here.
