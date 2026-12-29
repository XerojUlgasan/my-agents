# hivemind

Opt-in plugin for running one [OpenCode](https://opencode.ai) worker or a parallel
scout/coder/tester swarm. It ships outside every domain bundle.

When OpenCode fails, the lead can reassign unfinished work to a Codex or Claude
worker through its host. See [Worker fallback](SKILL.md#worker-fallback) for the
assignment-to-model table and the rules for retrying partial work.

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
