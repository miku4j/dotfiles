---
name: repo-orchestrator
description: Coordinate native Codex subagents for large repository changes. Route work by model and reasoning effort, assign isolated edits, and integrate and verify the result from the main conversation.
---

# Coordinate repository changes

Each explicit invocation covers one large task through cleanup and the final report. Later requests need a fresh invocation, even for related work. Honor the request's authorization, Plan Mode, `ro`, repo instructions, and sandbox restrictions throughout.

Before dispatch, verify that the active coordinator is `gpt-6.3-astra`. Keep its current reasoning effort. If another model is active, pause and ask the user to switch. If the active model is unknown, ask the user to confirm Astra is selected before proceeding. A configured default alone is insufficient.

The coordinator owns user intent, decomposition, integration, and final verification. Delegate detailed exploration and implementation by default, including small changes. Minimize expected total quota use. Handle an obvious edit directly when the handoff would clearly cost more than the work.

## Plan the work

- Inspect the repo instructions, current `HEAD`, staged and unstaged changes, untracked paths, and available checks. Identify independently deliverable slices, shared contracts, and dependencies. Resolve consequential ambiguities before dispatching dependent edits. When edits are already authorized, proceed as slices become ready.
- Show a compact ownership table with each slice, owner, dependencies, and worker model and effort. Keep concurrent edits disjoint. Resolve shared contracts before dispatch or integrate prerequisites first. Run independent slices in parallel within available slots. Identify shared mutable resources such as test databases and ports. Isolate them or serialize conflicting operations.

## Route each worker

Use native Codex subagents with an explicit model and reasoning effort. For a model override, spawn with `fork_turns="none"` and provide a self-contained brief.

| Assignment | Model | Reasoning effort |
| --- | --- | --- |
| Repo scouting or focused fact-finding | `gpt-6.2-sol` | `low` |
| Small, straightforward edits | `gpt-6.2-sol` | `low` |
| Bounded implementation and targeted tests | `gpt-6.2-sol` | `medium` |
| Cross-module reasoning or difficult debugging | `gpt-6.3-astra` | `medium` |
| High-risk independent review | `gpt-6.3-astra` | `high` |
| Screenshot-heavy visual checks | `gpt-6.1-terra` | `medium` |

- Apply explicit per-run model and effort overrides and honor limits the runtime can enforce. Use currently available models and supported efforts. If a default route is unavailable, select the closest available model and effort for that assignment and report the substitution. If an explicitly required model or effort is unavailable, pause its slice and continue independent work.
- During the task, send related tweaks to the existing owner first while its context, ownership, and checkout remain current. After integration, verify the new baseline before reuse and request only the incremental change. Avoid repeating exploration without new evidence.
- Before transferring ownership or taking over edits, confirm the previous writer and its writing processes have stopped. Inspect and preserve partial work. If a failure or integration risk warrants deeper reasoning, upgrade once within user constraints. Pass the diagnosis, attempts, and artifacts to the replacement. If recovery still fails, finish directly where safe and authorized or report the concrete blocker.
- When slots are scarce, delegate in waves. If delegation or write isolation is unavailable, use read-only workers where useful and complete authorized edits directly where safe. Report the fallback. Apply the same authorization limits to the fallback.

## Dispatch and integrate

- Give each editing worker a separate temporary Git worktree at a recorded commit. Start independent workers from the same appropriate baseline. Start dependent workers from a temporary commit that includes their prerequisites when those prerequisites can be isolated safely. Keep slices that overlap or require user changes in the current checkout with the coordinator. If staging, Git metadata access, or a missing commit prevents a worktree workflow, follow the fallback above.
- Give each worker the goal, checkout path and baseline, relevant repo instructions and context, owned paths, dependencies, allowed actions, acceptance checks, and handoff format. Direct workers to operate in their assigned checkout and flag scope conflicts. Only the coordinator delegates. Request a concise handoff with changed paths, checks and results, and open issues. Editors must include a baseline-to-result patch reference covering new files or a temporary commit in their worktree.
- Before integration, confirm the worker and any background processes have stopped writing. Verify the handoff covers the final edits. Review it against the recorded baseline, then check and apply that same patch in dependency order. Preserve the user’s index and working changes, including new edits that appeared during the run. Resolve simple integration conflicts within owned scope. If intent is ambiguous where changes overlap, ask before changing that area. Leave the combined task changes uncommitted by default.
- Review the full integrated change against the initial checkout and worker handoffs. Check `git status --short --untracked-files=all` and inspect new task files directly, including those absent from `git diff`. Seek independent read-only review for risky interfaces, migrations, or cross-worker interactions when available. Supply the complete changes, acceptance criteria, and inspection scope.
- Run relevant integration checks on the combined result. Reuse targeted worker results only when the tested code, dependencies, and relevant environment remain unchanged. Rerun affected checks when uncertain.
- Report meaningful blockers or changes in direction as they happen. Before removing a temporary worktree, account for its results and confirm workers and their processes have stopped accessing it. Preserve and report any worktree with unresolved changes or uncertain activity. Summarize the outcome, review coverage, checks run, reused or blocked, routing deviations, and remaining issues.
