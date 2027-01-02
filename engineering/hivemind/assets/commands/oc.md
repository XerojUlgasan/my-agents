---
description: Delegate a single task to one worker at a time
allowed-tools: Bash(node:*), Bash(git diff*), Read(*)
---

Apply **Lead contract**, **T3 project check** and **Worker fallback** in `$HIVEMIND_HOME/SKILL.md` before dispatch and throughout follow-up work.

Delegate this single task to one worker at a time. Task: $ARGUMENTS

For edits, obtain an authorized isolated worktree first. Pass its verified absolute path with `--dir`. For a read-only task, pass the verified absolute target directory. Use OpenCode when eligible.

node "$HIVEMIND_HOME/scripts/oc-worker.mjs" --no-retry --run hive-<timestamp> --label single --timeout 600 --dir "<absolute-target-or-worktree>" "$ARGUMENTS"

Then:
1. Parse the single JSON line output: fields {ok, result, tokens, cost_usd, duration_ms}.
2. For `ok:false` or missing deliverables, apply **Worker fallback** to this assignment before reporting the result.
3. If the task was read-only, summarize result concisely for me.
4. If the task wrote files, assign an independent reviewer to check the diff. Show the diff before commit. Integrate only when authorized. Delegate in-scope fixes and retests until complete or blocked.

Use only the compact OpenCode response and the host's result for a fallback worker. Use `/swarm` for parallel assignments.
