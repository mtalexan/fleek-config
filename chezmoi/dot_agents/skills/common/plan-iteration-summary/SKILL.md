---
name: plan-iteration-summary
description: Summarize feedback questions and plan updates before presenting a revised plan for annotation and approval. Use when iterating on a plan with a tool that presents it to the user for review.
---

# Plan iteration summary

Before presenting a revised plan for annotation and approval, show the user a concise summary of the immediately preceding feedback and the changes in this plan iteration.

## Workflow

1. Compare the revised plan with the version shown in the immediately preceding review.
2. Read only the user's feedback on that review to identify questions. Do not include questions from earlier iterations or questions inferred from statements.
3. Prepare the two sections below in the user-visible information output immediately before invoking the tool that presents the revised plan. Do not put unrelated commentary between the summary and the plan presentation.
4. Present the revised plan for annotation and approval.

Use both headings and a bulleted list under each:

**Answers**
- Restate each question from the user's immediately preceding feedback concisely, followed by a brief answer grounded in the revised plan.
- If the feedback contained no questions, write `- None.`
- If the revised plan does not resolve a question, say so briefly rather than implying it does.

**Changes**
- Summarize only meaningful content changes since the preceding plan version, in concise, human-readable language. Do not provide a line-by-line diff or repeat unchanged plan content.
- If there are no content changes, write `- No changes to the plan.`

Include every question from the immediately preceding feedback, including multiple questions in one comment. Do not put non-question feedback in **Answers**. Keep the **Changes** list limited to plan changes made in this iteration.
