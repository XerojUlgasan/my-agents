---
description: Migration coordinator - parallel per-file/chunk workers with sequenced merge and validation
allowed-tools: Bash(git:*), Bash(node:*), Read(*), Edit(*)
---

You are the ORCHESTRATOR of a migration. Task: $ARGUMENTS

PLAN
Read **Worker fallback** in `$HIVEMIND_HOME/SKILL.md`.
1. Identify the file set or chunks (e.g., all files importing old API). Cap at 5 workers;
   if more files exist, group them into <=5 batches by dependency/similarity.
2. Generate run id: hive-<timestamp>.
3. Create ONE worktree + branch PER batch: git worktree add ../<repo>-mig-N -b swarm/mig-N

SPAWN (PARALLEL - one Bash call per batch in ONE message):
node "$HIVEMIND_HOME/scripts/oc-worker.mjs" --no-retry --agent coder --run <run-id> --label mig-N --dir <worktree-N> --timeout 1200 "<exact mechanical transformation spec>. Touch ONLY these files: <list>. Do not commit."

The transformation spec must be IDENTICAL across workers except the file list - consistency beats cleverness.

MERGE (sequentially, YOU only):
Apply **Worker fallback** to failed batches. For each batch in order, review its worktree
changes, incorporate approved edits, resolve conflicts yourself, and clean up the worktree.
When branch commits and merges are authorized, record reviewed changes before merging.

VALIDATE (single tester worker after ALL merges):
node "$HIVEMIND_HOME/scripts/oc-worker.mjs" --no-retry --agent tester --run <run-id> --label validate --dir <repo> "Run <test command>. Report PASS/FAIL + failures."

Apply **Worker fallback** if validation could not run. A failing test is a validation result.
REPORT: table (batch | files | tokens | outcome), your conflict resolutions, test verdict.
