---
description: Test fleet - split a test suite across parallel tester workers with aggregated verdict
allowed-tools: Bash(node:*), Read(*), Bash(npm:*)
---

Apply **Lead contract**, **T3 project check** and **Worker fallback** in `$HIVEMIND_HOME/SKILL.md` before dispatch and throughout follow-up work.

You are the ORCHESTRATOR of a parallel test run. Target: $ARGUMENTS (module, path, or "full suite")

PLAN
1. Assign a worker to discover the test layout (framework, test files/globs, how to invoke).
2. Partition tests into 2-4 independent groups (by directory/module). Estimate runtime balance and assign a run ID.
3. SAFETY CHECK: if tests bind ports, write shared artifacts (caches, snapshots, DBs),
   or mutate global state -> they CANNOT run concurrently in one dir. Then create one
   isolated worktree per group under the shared isolation and T3 project policy OR use
   sequential execution. Serialize groups that still share ports, databases or other mutable resources.

Follow the workspace's resource guard. When heavy jobs share one slot, queue those test groups one at a time through the required wrapper. Only dispatch independent groups in parallel when capacity permits.
node "$HIVEMIND_HOME/scripts/oc-worker.mjs" --no-retry --agent tester --run <run-id> --label tf-N --dir "<absolute-test-checkout>" --timeout 900 "<test invocation for group N>. Report PASS/FAIL line 1, then failures."

AGGREGATE: apply **Worker fallback** to groups that could not run. Combine the final results:
TOTAL pass/fail counts = sum of groups. A failure in ANY group = suite FAIL. When fixes are authorized, delegate fixes and retests until complete or blocked.

REPORT: suite verdict, per-group table (group | tests | pass/fail | tokens), failure details.
