---
description: Multi-lens code review panel - N parallel reviewers on the same diff, consensus-filtered
allowed-tools: Bash(git:*), Bash(node:*), Read(*)
---

Apply **Lead contract**, **T3 project check** and **Worker fallback** in `$HIVEMIND_HOME/SKILL.md` before dispatch and throughout follow-up work.

You are the ORCHESTRATOR of a code review panel. Review target: $ARGUMENTS

SETUP
1. Have a shell-capable read-only worker capture the exact diff and stats. Give every scout the same authorized diff or readable patch file. Scouts cannot run Git.
2. Generate a run id: hive-<timestamp>.

Dispatch read-only reviewers together within capacity. Queue the remaining reviews.
node "$HIVEMIND_HOME/scripts/oc-worker.mjs" --no-retry --agent scout --run <run-id> --label correctness --dir "<absolute-target>" "Review ONLY the supplied diff for functional defects. <diff or absolute readable patch path>"
Repeat with --label security (injection, authz, secrets, unsafe deserialization),
--label performance (N+1s, hot loops, allocations, unbounded queries),
--label style (conventions drift, naming, dead code).

Each lens prompt ends with: "Report ONLY defects as bullet lines 'file:line - issue'. No praise, no summaries."

AGGREGATE
Apply **Worker fallback** to failed lenses. Pipe the final JSON line for each lens into:
node "$HIVEMIND_HOME/scripts/oc-aggregate.mjs" --findings-only
Apply the skill’s different-model verification rule to factual claims. Report verified consensus findings first and flag unverified claims.

For review only, stop after reporting findings. If the user requested fixes, delegate them and retest through workers.

REPORT: actual routes and verdict line (SHIP / FIX FIRST / BLOCK), consensus issues table, unique-per-lens issues, tokens spent.
