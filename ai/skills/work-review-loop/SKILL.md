---
name: work-review-loop
description: Use only when explicitly invoked to implement a task and repeat fresh, independent subagent reviews until the full change passes correctness and code-quality review.
---

# Work–review loop

The main agent owns the work. Invoking this skill authorizes fresh reviewer subagents. Respect the user's scope and mode throughout.

1. Identify the task's acceptance criteria, constraints, and any pre-existing changes. Implement the task and run relevant checks allowed by the current mode.
2. Start a new read-only reviewer subagent for the current revision. Never resume a previous reviewer or fork the worker's conversation. Send a self-contained brief with the original task, acceptance criteria, constraints, review scope (including how to identify the full task diff and distinguish pre-existing changes), and the review instructions below. Do not include previous reviews, fix summaries, or the worker's reasoning.
3. Fix actionable findings and rerun relevant checks. If a finding appears wrong, verify it against the code and requirements before changing anything. Make any missing verification available independently; do not brief the next reviewer on the dispute. Return to step 2, reviewing the full task change each time rather than just the latest patch.
4. Finish successfully only when all required checks pass and a fresh reviewer returns `PASS` for the same revision. Fix failed checks and repeat when possible. If fresh review is unavailable, a required check cannot run or still fails, progress stalls, or a user decision or authorization is needed, report the blocker instead of claiming success. Run routine rounds without asking for permission or narrating each round. Summarize the outcome and checks at the end.

## Instructions to include in every reviewer brief

Review independently and do not edit files or make other side effects. Inspect the full task change and relevant callers, tests, and surrounding code. Use inspection and checks only as allowed by the current mode.

- **Correctness:** Check the original requirements, normal entry points, edge cases, regressions, and failure handling. Flag missing verification when it prevents you from assessing a requirement.
- **Code quality:** Look for concrete maintainability problems even when the code works: needless complexity or abstraction, duplicated logic that can drift, unclear naming or control flow, brittle coupling, and departures from established patterns that have a real cost. Assess the change in context. Style preferences, speculative refactors, and unrelated issues do not block approval unless they prevent verification of the task.
- For each actionable finding, cite the file and line, explain the impact, and suggest the smallest useful fix. Report what you checked and any verification limits.

Return exactly one verdict: `PASS` when the review is complete with no actionable findings; `CHANGES REQUIRED` when there are actionable findings; or `BLOCKED` when required verification cannot be completed. An incomplete review cannot pass.
