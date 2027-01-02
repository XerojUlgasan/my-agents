---
description: Migration coordinator - parallel per-file/chunk workers with sequenced merge and validation
allowed-tools: Bash(git:*), Bash(node:*), Read(*), Edit(*)
---

Apply **Lead contract**, **T3 project check** and **Worker fallback** in `$HIVEMIND_HOME/SKILL.md` before dispatch and throughout follow-up work.

You are the ORCHESTRATOR of a migration. Task: $ARGUMENTS

PLAN
1. Assign a scout to identify the file set or chunks (e.g., all files importing old API). Cap at 5 workers;
   if more files exist, group them into <=5 batches by dependency/similarity.
2. Generate run id: hive-<timestamp>.
3. Apply the shared isolation and T3 project policy: assign one isolated worktree per writing batch.

Dispatch ready, independent batches together within capacity. Start dependent batches on the reviewed result of their prerequisites.
node "$HIVEMIND_HOME/scripts/oc-worker.mjs" --no-retry --agent coder --run <run-id> --label mig-N --dir "<absolute-worktree-N>" --timeout 1200 "<exact mechanical transformation spec>. Touch ONLY these files: <list>. Do not commit."

The transformation spec must be IDENTICAL across workers except the file list - consistency beats cleverness.

MERGE (sequentially, YOU only):
Apply **Worker fallback** to failed batches. For each batch in order, assign an independent reviewer, incorporate approved edits when authorized and delegate conflict fixes and retests. Report blockers.
When branch commits and merges are authorized, record reviewed changes before merging.

VALIDATE (one tester on the integrated result):
node "$HIVEMIND_HOME/scripts/oc-worker.mjs" --no-retry --agent tester --run <run-id> --label validate --dir "<absolute-integrated-checkout>" "Run <test command>. Report PASS/FAIL + failures."

Apply **Worker fallback** if validation could not run. A failing test is a validation result.
REPORT: table (batch | files | route | tokens | outcome), conflict resolution, test verdict and blockers.
