# hivemind

Opt-in plugin for running one [OpenCode](https://opencode.ai) worker or a parallel
scout/coder/tester swarm. It ships outside every domain bundle.

The [lead](SKILL.md#lead-contract) delegates even small requests, checks the
evidence and integrates approved changes. Workers handle implementation,
independent review, fixes and retests. If OpenCode cannot run, follow
[Worker fallback](SKILL.md#worker-fallback) for eligible Codex or Claude workers.

## Working in another local repository

Keep the conversation in `my-agents`. Name the destination or give its absolute path.
[Hivemind checks the target](SKILL.md#t3-project-check) and brings results back here.

- “Investigate the booking flow in event_management_v2.” A native scout reads the verified local checkout.
- “Fix the bug in the assigned local worktree.” A worker uses that isolated checkout if allowed, or returns a patch for review. A patch still needs an authorized checkout for integration and testing.
- “Start a new local thread in event_management_v2 to implement the fix in a worktree. Report back here.” T3 opens the requested project thread and the lead follows its result from here.

Local subagents do not require a linked machine. Only explicit thread requests create a new top-level thread.

## Data flow

Hosted workers send their prompts, files and diffs to the selected provider.
The OpenCode and fallback routes each require appropriate access to that material.

To keep code on your machine, pass `--model` pointing at a locally served model (for
example an Ollama or LM Studio provider configured in your opencode config). With any
hosted model, delegate only code you are allowed to send to that provider, and never
delegate secrets.

## Install and use

```bash
/plugin marketplace add alirezarezvani/claude-skills
/plugin install hivemind@claude-code-skills
```

See [SKILL.md](SKILL.md) for prerequisites, setup, the invocation contract and the
swarm flow. License: MIT (see [LICENSE.txt](LICENSE.txt)).
