---
name: hivemind
description: "Use for $hivemind, /hive, /oc, parallel swarms or delegating work to another local repository while coordinating here. Supports native workers, OpenCode and Codex or Claude fallback."
---

# Hivemind: Lead Agent with OpenCode Workers

## Lead contract

Apply this to `$hivemind:hivemind`, `$hivemind`, every bundled command and tasks routed here. Workers complete only their brief and return results or blockers to the lead. They never dispatch other workers.

1. **Dispatch first.** Check scope, instructions, permissions and routing. Use [the router](assets/commands/hive.md) unless a command was specified. Send discovery to a scout. Give small or coupled tasks to one worker. Dispatch independent assignments in parallel within capacity, then have a tester check the combined changes. Sequence dependencies and overlapping edits.
2. **Assign the whole request.** Track each deliverable, owner, dependencies and evidence. Workers investigate, implement, write tests, run QA, capture screenshots, review, fix and retest. A scout or reviewer alone cannot fulfill an implementation request. The lead coordinates, checks evidence, decides acceptance and integrates authorized changes. Honor explicit personal assignments. For “test it yourself”, the lead must personally test the integrated result while workers still own implementation and fixes.
3. **Continue after every result.** Dispatch newly ready work. A failed check is a finding. Keep remaining coverage open. For authorized fixes, send the defect to a coder, then assign independent review and retesting on the integrated change. Writers never review their work. Review-only requests end with findings. Missing deliverables, including a preflight-only reply, trigger [worker fallback](#worker-fallback) even on a successful exit.
4. **Limit lead work.** Before the first dispatch and between dispatches, allow at most **5 direct work calls, including at most 3 lookups**. Count batched operations separately. Only mandatory instructions, safety, coordination, authorized integration and explicitly user-reserved steps are exempt. Reserve direct calls for small spot checks. At either limit, dispatch remaining work or await assigned results. Only a real assignment resets the count. Dummy dispatches never count. If no worker can run, exhaust fallback before direct work.

Honor user scope, provider, model, effort and data restrictions throughout. Check remaining budget and capacity before each dispatch, including retries. Use native workers first across local repos. Else try eligible OpenCode then host workers.

## T3 project check

Stay here. Resolve each repo by path or active name in paginated `t3_project_list`. Compare `t3_worktree_status` with the actual Git root, origin, branch, required revision and relevant staged, unstaged and untracked changes. If identity remains ambiguous, ask for the correct path before dispatch. Never change the parent checkout to reach another repo.

1. **Same local project.** For local `delegate_task`, omit `target.projectId` and `target.environmentId`. Use `isolation: "worktree"` for writers. The child starts at the parent commit without uncommitted edits.
2. **Another local repo.** Local `delegate_task` cannot switch projects, even with this machine's environment ID. Prefer a native subagent for investigation. Give it the verified absolute target path, revision, allowed files and target instructions. Set each command's working directory to that path or use `git -C`. For eligible OpenCode workers, pass the absolute directory via `--dir`. Never default to the parent directory. Keep local requests on this machine.
3. **Local implementation.** Verify worktree ownership, base and required edits. Use a supported writer in that dedicated worktree and independently review its diff. Respect destination isolation and attachment rules. If no writer has that access, have a local worker propose a secret-free patch from the exact base. After independent review, run `git -C "<authorized-isolated-checkout>" apply --check` against the exact state to be integrated. Apply approved changes and assign QA there. If isolation is missing, report the patch as unapplied, integration and QA blocked, and offer a destination thread.
4. **Requested destination thread.** Only when the user requests a new thread, use `t3_thread_launch` with the verified local `projectId`, `notifyOnCompletion: true` and `workspaceStrategy`. Use `type: "worktree"` with the requested `baseRef`, otherwise the remote default branch and `startFromOrigin: true`. For unpublished work or no remote, use the required local base and `startFromOrigin: false`. Bind a requested dedicated checkout with `type: "existing_worktree"` and its exact `worktreePath`. Assign one outcome without further delegation. Verify the returned project and checkout, follow completion via `t3_thread_read` or `t3_thread_wait`, and report its link and results here. A subagent request alone never creates a thread.
5. **Linked machine.** For authorized remote work, check `t3_environment_links` and the linked machine's projects. Verify identity and access. Pass the linked `target.environmentId` and `target.projectId` together. Never retry with the local environment ID. For a stale checkout, supply the correct revision and authorized patch or block writes.

Every worker reads the target's applicable instructions, verifies its actual directory, base and required changes before work, and returns evidence with its checkout, branch and revision. Supply missing authorized changes as a patch or stop. Never create a child's T3 worktree in the shell. Keep fixes, review and retests on the same verified state. Never substitute a remote machine, wrong repository or stale revision during fallback.

## Prerequisites (external dependency)

The OpenCode route requires the external [OpenCode CLI](https://opencode.ai).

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

When slash commands or `HIVEMIND_HOME` are unavailable, use this skill directory as the root and read the corresponding file in `assets/commands/`. `scripts/oc-worker.mjs` launches an OpenCode attempt,
and any configured OpenCode agent name works with `--agent`.

Runtime state (`.runs/*.jsonl`) is written inside this folder and is gitignored.

## Components and commands

Find worker scripts under `scripts/`, commands and personas under `assets/`. Use `oc-status.mjs <run-id>` for OpenCode progress.

- `/hive <task>` selects a route. `/oc <task>` delegates one task.
- `/swarm`, `/review-panel`, `/research-sweep`, `/migration` and `/test-fleet` provide parallel or sequenced workflows.
- `scout` is read-only, `coder` implements in an isolated worktree, `tester` runs tests without editing source.

## Invocation contract

```
node "<skill-dir>/scripts/oc-worker.mjs" [--agent scout|coder|tester] [--dir <path>] [--model <p/m>] [--timeout 900] [--run <id> --label <name>] [--json] [--no-retry] "TASK TEXT"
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

The launcher checks `127.0.0.1:4096`, starts `opencode serve` if offline and falls back to cold start.

`HIVEMIND_SERVER_URL` overrides that address (default `http://127.0.0.1:4096`). It must be a
valid URL with a numeric port; anything else fails fast with a single `stage:"args"` JSON line
rather than reaching the spawned process.

## Verify instead of re-reading (do this before you trust a claim)

Send factual claims to a verifier, including findings from review panels. This check cannot replace independent review or QA.

```
node "$HIVEMIND_HOME/scripts/oc-verify.mjs" --dir "<absolute-worker-directory>" --claims findings.json --run <id>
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

Use [the single-worker command](assets/commands/oc.md). Isolate edits. Have another worker review the diff and show it before commit. Summarize read-only results.

## Swarm flow (multi-worker)

1. Group work into 2–5 independent assignments per wave. Give each writer its own worktree through the host. Sequence shared-file changes.
2. Dispatch independent workers in parallel where supported, with `--run` and `--label` for each OpenCode worker.
3. Assign a separate reviewer and a tester for the required checks. Delegate fixes and retests until acceptance or a reported blocker.
4. Lead checks evidence and approves authorized integration. Report each assignment, agent, token count when known, and outcome.

## Benchmarking

```
node scripts/bench/run-bench.mjs --repo <project> [--configs a,b,c] [--task 1-5]
```
Appends JSONL records (ts, config, tokens, cost, duration) to `bench-results.jsonl`.
Grade artifacts blind with `grader-prompt.md` (grader sees only task spec + output).
Configs: A=claude solo baseline, B=opencode solo, C=claude orchestrating 2 workers.

## Worker fallback

Reassign only failed or incomplete work. Skip permanent failures. Try each eligible host route once per failure.

1. Correct invalid arguments, paths or request setup before dispatching again. Access, scope and budget restrictions carry over to every route. A fallback worker needs authorized provider access, workspace access, tools and remaining capacity.
2. For a transient OpenCode failure, make one OpenCode retry. When the failure identifies an unavailable model or provider, retry with an explicit alternative only if the current OpenCode catalog lists that route and it is approved for the assignment's capability, data and cost constraints. Otherwise continue to the host fallback. Skip the OpenCode retry if the CLI is missing (`exec` with `ENOENT`) or the runner is confirmed down. Share a confirmed runner outage across the current run so pending tasks skip it too.
3. Select a host worker using the table below. Try the eligible model on the lead's provider first, then the equivalent model on the other provider if the first route is unavailable. Resolve each exact model and effort against the current host catalog, including tool and worktree support. Use native dispatch only if it can pin that route and scope. Where [project targeting](#t3-project-check) permits, use T3 `delegate_task` for cross-provider dispatch or an exact route unavailable through native tools, with the catalog's provider instance, model ID and effort option. Follow the host's dispatch and completion rules. A missing tool, unknown capability or unsupported model makes that route ineligible.
4. Before any retry or handoff, confirm the prior attempt has stopped and inspect its worktree and other side effects. Give the next worker the original assignment, scope, workspace rules, expected evidence and any usable partial work. Keep scouts and reviewers read-only, and keep testers from editing source. Reuse the assignment's isolated worktree for writes when the host can target it. Otherwise use a supported isolated worktree only if it includes the required base and partial changes.
5. Exhaust all eligible authorized OpenCode and host routes, including applicable alternate providers and models, before taking over any remaining work directly. Never bypass permissions, data-sharing limits or costs. Before direct work, report exhausted routes and why they failed. Mark only the remaining authorized work `[orchestrator-sourced]`. Report unmet requirements, including independent review or verification, as unverified. Record the provider, model, effort and outcome. Leave missing token counts unknown.

| Assignment | Codex worker ID | Claude worker ID | Effort |
|---|---|---|---|
| File lookup, fact extraction or a named check | `gpt-6-luna` | `claude-haiku-5-5` | `medium` |
| Focused investigation or a small fix with clear checks | `gpt-6-luna` | `claude-haiku-5-5` | `high` |
| Routine implementation or test writing | `gpt-6.1-terra` | `claude-sonnet-5-6` | `medium` |
| Multi-module debugging, independent code review or integration QA | `gpt-6.1-terra` | `claude-sonnet-5-6` | `high` |
| Specific unsolved work that needs more than a standard worker | No Codex worker | `claude-sonnet-5-6` | `xhigh`, only under an Astra, Opus or Fable lead |

Choose the smallest capable worker for the actual assignment, regardless of its OpenCode agent label. Workers rank strictly below the lead. In descending order, the tiers are Astra/Opus/Fable, Sol, Sonnet `xhigh`, Terra/Sonnet, and Luna/Haiku. Reserve Astra, Sol, Opus and Fable for lead roles. A provider failure never raises the worker tier or justifies sending work to a model below the task's needs. For verification, also exclude the model that produced the claims.

## Fleet patterns

Interactive OpenCode workers require `--no-retry --run <id> --label <name>`. When 3+ workers report findings, run `oc-aggregate.mjs`. Lead with consensus. Report each assignment's actual route, outcome, known tokens and any takeover. Preserve the original label when replacing a failed attempt.

Require isolated worktrees for all writers. Follow the [project check](#t3-project-check) on every handoff.

## Platform and cost limits

On Windows set `OPENCODE_GIT_BASH_PATH` to Git Bash. The script resolves `opencode.exe` through the npm shim because Node cannot spawn `.cmd` directly. Space out retries on rate limits. Benchmark C consumes Claude tokens.

## Anti-patterns

| Anti-pattern | Why it breaks | Do this instead |
|---|---|---|
| Letting a worker review or approve its own work | Self-review misses defects | An independent worker reviews. The lead accepts and integrates |
| Parallelizing dependent or shared-file writes | Causes conflicts and corrupts work | Sequence dependencies and parallelize independent work |
| Retrying a failing worker indefinitely | Burns rate limit and stalls the task | Follow [Worker fallback](#worker-fallback) and cap attempts on each route |
| Sending private code to an unapproved host | Worker prompts leave the machine | Skip that route |
| Trusting `cost_usd: 0` as a permanent guarantee | The free tier belongs to opencode and can change | Re-check pricing before relying on zero cost for bulk work |

## Cross-references

- `engineering/llm-cost-optimizer` for costs before selecting a workflow
- `engineering/agent-harness` for lead orchestration
- `engineering/workflow-builder` for deterministic pipelines
- `engineering/skills` and `engineering/write-a-skill` for authoring conventions
