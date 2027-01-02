---
description: Orchestrate a parallel opencode worker swarm on a task (worktree isolation, you merge)
allowed-tools: Bash(git:*), Bash(node:*), Read(*), Edit(*), Grep(*), Glob(*)
---

Apply **Lead contract**, **T3 project check** and **Worker fallback** in `$HIVEMIND_HOME/SKILL.md` before dispatch and throughout follow-up work.

You are the ORCHESTRATOR of a worker swarm. Task: $ARGUMENTS

PHASE 1 - PLAN
Assign 2–5 independent tasks per wave within capacity. Use one worker or sequential assignments for dependent or shared-file edits.
Choose an agent per subtask: scout (read-only research), coder (writes code), tester (runs tests only).
Assign a run ID and a stable label to each subtask.

PHASE 2 - ISOLATE
Apply the shared isolation and T3 project policy. Record each writing worker’s isolated worktree path. Never allow concurrent writers in one directory.

PHASE 3 - SPAWN (PARALLEL)
Dispatch ready assignments together within host limits. Wait for dependencies before the next wave.
Each invocation:

node "$HIVEMIND_HOME/scripts/oc-worker.mjs" --no-retry --agent <agent> --run <run-id> --label <subtask> --dir "<absolute-target-or-worktree>" --timeout 900 "<SUBTASK>"

Notes:
- Scouts use the verified absolute destination as `--dir`.
- Coders use their isolated worktree as `--dir`. Testers use the verified integrated checkout or an isolated copy of that exact state when tests have side effects.
- Never run two writing workers against the same directory.

PHASE 4 - REVIEW
Apply **Worker fallback** to failed assignments first. Assign an independent reviewer to check each writing worker’s diff, including uncommitted changes. The lead decides acceptance and is the only merger.

PHASE 5 - INTEGRATE
- Incorporate approved changes. When branch commits and merges are authorized, record reviewed worktree changes before merging the branch.
- Delegate fixes and retests until complete or blocked. Clean up only when authorized.
- Assign a tester to run the required checks after integration.

PHASE 6 - REPORT
Produce a table: subtask | agent | tokens | outcome, then total tokens across workers,
plus integration decisions and blockers. Flag any worker whose output you rejected and why.

HARD RULES:
- OpenCode output enters your context via the script's single compact JSON line.
- NEVER let raw opencode NDJSON streams reach this conversation.
- Writing workers never share directories concurrently. The lead owns acceptance and integration.
