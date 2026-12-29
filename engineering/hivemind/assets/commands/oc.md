---
description: Delegate a single task to one headless opencode worker (free model)
allowed-tools: Bash(node:*), Bash(git diff*), Read(*)
---

Delegate this single task to one worker at a time. Task: $ARGUMENTS

Read **Worker fallback** in `$HIVEMIND_HOME/SKILL.md`. Start with OpenCode:

node "$HIVEMIND_HOME/scripts/oc-worker.mjs" --no-retry --timeout 600 "$ARGUMENTS"

Then:
1. Parse the single JSON line output: fields {ok, result, tokens, cost_usd, duration_ms}.
2. If `ok:false`, apply **Worker fallback** to this assignment before reporting the result.
3. If the task was read-only, summarize result concisely for me.
4. If the task wrote files, run git diff and show me what changed before I commit anything.

Use only the compact OpenCode response and the host's result for a fallback worker. Use `/swarm` for parallel assignments.
