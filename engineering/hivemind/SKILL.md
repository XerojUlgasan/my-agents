---
name: hivemind
description: "Use when delegating grunt work to free opencode workers instead of spending Claude tokens: one worker or a scout, coder and tester swarm in worktrees. Triggers on 'spawn a worker', 'swarm', 'delegate to opencode' or /oc."
---

# Hivemind: Lead Agent with OpenCode Workers

The lead plans, reviews and integrates work. OpenCode runs the first worker attempt.
When an eligible attempt fails, the lead follows [Worker fallback](#worker-fallback).

## Prerequisites (external dependency)

This skill is a thin orchestration layer over **[opencode](https://opencode.ai)**, a
third-party CLI. It is not bundled — install and authenticate it yourself first:

| Requirement | Notes |
|---|---|
| Node.js >= 18 | The scripts use `fetch` and `node:timers/promises`. |
| `opencode` CLI on `PATH` | `npm i -g opencode-ai` (or the installer opencode documents). |
| Provider credentials where required | Use `opencode auth login` to connect the selected provider when it requires credentials. |
| OpenCode model | OpenCode uses its configured model when `--model` is omitted. Check the selected model, availability and cost before dispatch. |
| Windows only: `OPENCODE_GIT_BASH_PATH` | Point at `C:\Program Files\Git\bin\bash.exe`, set persistently. |

## Data flow (read before installing)

Hivemind is opt-in and ships outside every domain bundle. A hosted worker sends
its prompt, files and diffs to its selected provider. The lead applies the
same data-sharing scope when selecting a fallback provider.

To keep code local, point `--model` at a model served on your own machine (for
example an Ollama or LM Studio provider configured in your opencode config). With a
hosted model, delegate only code you are allowed to send to that provider, and never
delegate secrets.

## Setup

1. Put this skill folder wherever your agent loads skills from (e.g. `~/.claude/skills/hivemind`).
2. Export `HIVEMIND_HOME` pointing at that folder — the bundled slash commands use it:
   ```
   export HIVEMIND_HOME="$HOME/.claude/skills/hivemind"
   ```
3. Copy the bundled assets into place:
   - `assets/commands/*.md` -> `~/.claude/commands/` (the `/hive`, `/oc`, `/swarm`, ... entry points)
   - `assets/agents/*.md` -> `~/.config/opencode/agent/` (the scout / coder / tester worker personas)

The lead can follow the bundled command instructions directly when the slash
commands are unavailable. `scripts/oc-worker.mjs` launches an OpenCode attempt,
and any configured OpenCode agent name works with `--agent`.

Runtime state (`.runs/*.jsonl`) is written inside this folder and is gitignored.

## Components

| Path (relative to this skill dir) | Purpose |
|---|---|
| `scripts/oc-worker.mjs` | Runs an OpenCode attempt and returns compact JSON. The lead launches fallback workers through its host. |
| `scripts/oc-status.mjs` | Fleet progress from run logs (`oc-status.mjs <run-id>`) |
| `scripts/oc-aggregate.mjs` | Dedupe/synthesize N worker outputs; consensus findings first |
| `scripts/bench/run-bench.mjs` | Benchmark configs A (claude solo), B (opencode solo), C (orchestrated swarm) |
| `scripts/bench/grader-prompt.md` | Blind grading rubric (max 12 pts + PASS/FAIL gate) |
| `scripts/oc-verify.mjs` | Fan a worker's claims to a verifier on a DIFFERENT model; returns counts + `needs_review` |
| `assets/commands/` | Slash-command entry points to copy into `~/.claude/commands/` |
| `assets/agents/` | scout / coder / tester / verifier agent definitions for opencode |

Slash commands (ship in `assets/commands/`, copy to `~/.claude/commands/`):
- `/hive <task>` - AUTO-ROUTER. Classifies task -> single worker, generic swarm, or template. Default entry point; prefer this over manual routing.
- `/oc <task>` - single worker delegation
- `/swarm <task>` - generic parallel swarm
- `/review-panel <diff>` - 4-lens parallel review (correctness/security/performance/style) + consensus aggregation
- `/research-sweep <question>` - 3-5 parallel research angles, synthesized
- `/migration <task>` - batched per-worktree migration workers + sequenced merge
- `/test-fleet <target>` - partitioned parallel test runs with safety checks

Worker agents (ship in `assets/agents/`, copy to `~/.config/opencode/agent/`):
- **scout** - read-only research (no write/edit/bash)
- **coder** - implements one subtask in its worktree
- **tester** - runs tests only, never edits source

## Invocation contract

```
node "<skill-dir>\scripts\oc-worker.mjs" [--agent scout|coder|tester] [--dir <path>] [--model <p/m>] [--timeout 900] [--run <id> --label <name>] [--json] [--no-retry] "TASK TEXT"
```

Returns exactly ONE compact JSON line:
`{ ok, result, tokens:{total,input,output,cache}, cost_usd, duration_ms, label, agent, model }`

On failure: `{ ok:false, stage:"args"|"exec"|"api"|"parse"|"empty"|"schema", error }` with stderr capped at 300 chars.

`model` records the requested model, or `null` when the launcher delegates selection to OpenCode.
`--json` requires a JSON value in `result`. By default the script may retry an empty response
in plain format or make a corrective retry for invalid JSON. Interactive commands use
`--no-retry` so the lead sees each failure before deciding whether the work can be repeated.
A launch error includes its system error `code` when available, such as `ENOENT` for a missing CLI.

`--run <id>` + `--label <name>` append lifecycle events (start/done/fail) to `.runs/<id>.jsonl`
inside this skill dir. Use them for EVERY swarm worker so progress is recoverable via
`oc-status.mjs` even after orchestrator context loss.

The script auto-manages the shared server: health-checks `127.0.0.1:4096`, spawns `opencode serve` if needed, and falls back to cold start. The lead checks for partial writes and other side effects before retrying.

`HIVEMIND_SERVER_URL` overrides that address (default `http://127.0.0.1:4096`). It must be a
valid URL with a numeric port; anything else fails fast with a single `stage:"args"` JSON line
rather than reaching the spawned process.


## Verify instead of re-reading (do this before you trust a claim)

Re-checking every worker claim yourself costs more than the delegation saved. Send the
claims to a verifier instead:

```
node scripts/oc-verify.mjs --dir <same dir the worker saw> --claims findings.json --run <id>
```

Returns `{ confirmed, refuted, unsupported, unverified, needs_review[] }`. Read
`needs_review` only — those are the refuted and unsupported claims. Confirmed claims are
counts, not prose, and do not come back into your context.

HARD RULES for this stage:
- The verifier must run on a different confirmed model from the worker. The OpenCode verifier
  defaults to `opencode/nemotron-3.5-lightning-free`. Set `--model` if the verifier would
  otherwise duplicate the worker, or if the verifier model is unavailable. Apply [Worker fallback](#worker-fallback)
  when verification cannot run, keeping the read-only evidence and different-model requirements.
  Count any unverified claims as unverified.
- The verifier sees the FILES and the claims, never the worker's reasoning.
- It defaults to REFUTED when uncertain, because a false CONFIRMED is acted on unchecked.
- `unverified > 0` means the verifier skipped claims. Treat those as unverified, not passed.
- Still spot-check a sample yourself. Two free models agreeing is evidence, not proof.

## Free models are not always up

Free `opencode/*` models return provider 404s and empty bodies often enough that an
unattended swarm cannot depend on any one of them. Never hardcode a free model id: they
stop being free without warning. Pass `--model` explicitly for scheduled or bulk work, and
when a free model fails, follow [Worker fallback](#worker-fallback).

## Golden Rule (non-negotiable)

Raw opencode NDJSON streams must NEVER enter your context. All output arrives via the
script's single JSON line. Never pipe `opencode run --format json` directly into this
conversation; never re-implement what the script does.

## Single worker flow (/oc)

For one read-only question or small delegation: run `oc-worker.mjs --no-retry`.
Read-only tasks may omit `--agent`/`--dir`. Summarize `result` for the user.
If files were written: show `git diff` before letting the user commit.

## Swarm flow (multi-worker)

1. Decompose task into 2-5 INDEPENDENT subtasks (no shared files).
2. Writing workers get isolated worktrees FIRST: `git worktree add ../<repo>-wt-N -b swarm/N`.
3. Issue ALL worker invocations as PARALLEL Bash tool calls in ONE message.
4. Review every diff yourself (`git diff main...swarm/N`). YOU are the only merger.
5. Merge approved branches, remove worktrees, run tests.
6. Report table: subtask | agent | tokens | outcome + total worker tokens.

The lead owns integration and final review. Apply [Worker fallback](#worker-fallback)
to failed assignments before reviewing or integrating their results.

## Benchmarking

```
node scripts\bench\run-bench.mjs --repo <project> [--configs a,b,c] [--task 1-5]
```
Appends JSONL records (ts, config, tokens, cost, duration) to `bench-results.jsonl`.
Grade artifacts blind with `grader-prompt.md` (grader sees only task spec + output).
Configs: A=claude solo baseline, B=opencode solo, C=claude orchestrating 2 workers.

## Worker fallback

Apply this policy to each failed assignment in every interactive Hivemind flow. Successful assignments stay complete. A valid worker response that reports failing tests or defects is a result to investigate.

1. Correct invalid arguments, paths or request setup before dispatching again. Access, scope and budget restrictions carry over to every route. A fallback worker needs authorized provider access, workspace access, tools and remaining capacity.
2. For a transient OpenCode failure, make one OpenCode retry. When the failure identifies an unavailable model or provider, retry with an explicit alternative only if the current OpenCode catalog lists that route and it is approved for the assignment's capability, data and cost constraints. Otherwise continue to the host fallback. Skip the OpenCode retry if the CLI is missing (`exec` with `ENOENT`) or the runner is confirmed down. Share a confirmed runner outage across the current run so pending tasks skip it too.
3. Select a host worker using the table below. Try the eligible model on the lead's provider first, then the equivalent model on the other provider if the first route is unavailable. Resolve each exact model and effort against the current host catalog, including tool and worktree support. Use native dispatch only if it can pin that route and scope. Use T3 `delegate_task` for cross-provider dispatch or an exact route unavailable through native tools, with the catalog's provider instance, model ID and effort option. Follow the host's dispatch and completion rules. A missing tool, unknown capability or unsupported model makes that route ineligible.
4. Before any retry or handoff, confirm the prior attempt has stopped and inspect its worktree and other side effects. Give the next worker the original assignment, scope, workspace rules, expected evidence and any usable partial work. Keep scouts and reviewers read-only, and keep testers from editing source. Reuse the assignment's isolated worktree for writes when the host can target it. Otherwise use a supported isolated worktree only if it includes the required base and partial changes. The lead keeps integration, merge and review decisions.
5. If no suitable worker can run, complete the remaining work directly within the user's scope and mark it `[orchestrator-sourced]`. Report any unmet requirement, including an independent review or verification that could not run. Report the failed route, the provider/model and effort that actually took over, and the outcome. Use the assignment's original label in aggregation, replacing the failed record with the final result. Leave token counts unknown when the host does not report them.

| Assignment | Codex worker ID | Claude worker ID | Effort |
|---|---|---|---|
| File lookup, fact extraction or a named check | `gpt-6-luna` | `claude-haiku-5-5` | `medium` |
| Focused investigation or a small fix with clear checks | `gpt-6-luna` | `claude-haiku-5-5` | `high` |
| Routine implementation or test writing | `gpt-6.1-terra` | `claude-sonnet-5-6` | `medium` |
| Multi-module debugging, independent code review or integration QA | `gpt-6.1-terra` | `claude-sonnet-5-6` | `high` |
| Specific unsolved work that needs more than a standard worker | No Codex worker | `claude-sonnet-5-6` | `xhigh`, only under an Astra, Opus or Fable lead |

Choose the smallest capable worker for the actual assignment, regardless of its OpenCode agent label. The worker tier must be strictly below the lead's tier. In descending order, the tiers are Astra/Opus/Fable, Sol, Sonnet `xhigh`, Terra/Sonnet, and Luna/Haiku. Reserve Astra, Sol, Opus and Fable for lead roles. A provider failure never raises the worker tier or justifies sending work to a model below the task's needs. For verification, also exclude the model that produced the claims.

## Fleet patterns

Four reusable topologies ship as slash commands (see table above). Shared invariants:
parallel spawns when supported; `--run/--label` on every OpenCode worker; aggregation via
`oc-aggregate.mjs` when 3+ workers produce findings; consensus beats single-lens claims;
worktree isolation whenever any worker writes.

## Windows notes (hard-won)

- Requires `OPENCODE_GIT_BASH_PATH=C:\Program Files\Git\bin\bash.exe` (set persistently).
- The script resolves the REAL `opencode.exe` by parsing the npm `.cmd` shim — Node's
  EINVAL policy blocks spawning `.cmd` directly. Do not "simplify" resolver back to
  `where.exe` first-line.
- Check the current OpenCode catalog for model availability and cost. Use routes within the user's budget.

## Known limits

- Free-tier rate limits can 429 under heavy swarms; space out retries.
- Worker quality varies; always review diffs. Scout answers are evidence-cited.
- Bench config C consumes real Claude tokens for orchestration (~1-2k/task).

## Anti-patterns

| Anti-pattern | Why it breaks | Do this instead |
|---|---|---|
| Piping `opencode run --format json` straight into the orchestrator | Raw NDJSON floods context — the exact cost the skill exists to avoid | Always go through `scripts/oc-worker.mjs`, which returns one compact JSON line |
| Two writing workers in one directory | Concurrent edits corrupt each other's diffs | One git worktree per writing worker, created before the spawn |
| Letting a worker merge, review, or approve its own branch | Free-tier workers are the least reliable judges of their own output | The orchestrator is the only merger and the only reviewer |
| Spawning workers sequentially, one per message | Loses the entire wall-clock benefit of a swarm | Issue every worker invocation as parallel calls in ONE message |
| Retrying a failing worker indefinitely | Burns rate limit and stalls the task | Follow [Worker fallback](#worker-fallback) and cap attempts on each route |
| Delegating secrets, credentials, or private code | Worker traffic leaves for opencode's endpoints | Keep sensitive context in the orchestrator; send workers only what is safe to share |
| Trusting `cost_usd: 0` as a permanent guarantee | The free tier belongs to opencode and can change | Re-check pricing before relying on zero cost for bulk work |

## Cross-references

- `engineering/llm-cost-optimizer` — decide *whether* a task is worth delegating before Hivemind decides *how*
- `engineering/agent-harness` — harness patterns for the orchestrator side of the loop
- `engineering/workflow-builder` — for deterministic pipelines that do not need independent worker judgment
- `engineering/skills` and `engineering/write-a-skill` — authoring conventions used by the worker agent definitions in `assets/agents/`
