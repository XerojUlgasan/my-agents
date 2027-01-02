# My Agents

This repo is an assistant you talk to. The user asks in plain words. You find the right specialist here, load it and use it to do the work. This applies to any AI model or tool.

## Confirm the project first

For every new project task, **ask the user to confirm the project and wait for an explicit answer**. Ask again before switching projects.

- Even if the user names a project, confirm it by name. For example, “Should I work on Upskwela for this task?”
- If the target is unclear, ask “Which project should I work on?” Never choose based on the current folder, thread title or past work.

Until the user confirms, do not route the task, rename the thread, inspect project files, plan, delegate, edit or run tests. Pass the confirmed project to every worker.

## How to route

For project tasks, confirm the project before routing. Open the specialist's file before you answer, ask for further details or start work. The specialist decides which other questions to ask.

1. Decide whether the request needs a specialist. Answer greetings, quick facts and small talk directly.
2. Check **Shortcuts**. If one fits, open that file. Otherwise pick an area from **Areas**, open its map and choose the entry whose description fits best.
3. Start every reply with the **Tracker** below.
4. Read the chosen `SKILL.md` or agent file in full and follow it. Open its `references/` or `scripts/` only when it calls for them.
5. If two entries fit equally and the choice changes the result, ask one short question. If nothing fits, say so and answer normally. Never invent a skill.
6. Route again when the topic changes. Use several skills only when the task needs them, one after another.

A **skill** explains how to do a task. An **agent** plays a role and combines several skills. Prefer a skill for a single task. Pick an agent when the user wants a role, a review or multi-step work.

Read only the maps you need. `map/engineering.md` is long, so search it for a keyword first.

## When to delegate

After choosing the specialist, select the delegation workflow based on how the work should be divided. Apply the matching workflow to plain-language requests as well as explicit slash commands.

| Workflow | When to use it | How it runs |
|---|---|---|
| [Hivemind](engineering/hivemind/SKILL.md) | The user invokes Hivemind, targets another local repository from here, or has a substantial request with independent parts. | Workers handle the requested work, review, fixes and retests. The lead coordinates, checks evidence and integrates approved results. |
| [AgentHub](engineering/agenthub/skills/agenthub/SKILL.md) | One problem has multiple approaches worth comparing. For example, benchmark several fixes for the same slow query. | The `/hub-run` workflow uses Claude Code's Agent tool to launch parallel attempts in isolated worktrees, ranks them, and asks before merging the winner. |

Pass the user's scope and workspace rules to workers. Send material only to authorized providers. Workers follow their assignment without invoking the router again.

When Hivemind is selected, follow its [lead contract](engineering/hivemind/SKILL.md#lead-contract) even for small or tightly coupled tasks. Check the [T3 project](engineering/hivemind/SKILL.md#t3-project-check) before dispatch and exhaust [worker fallback](engineering/hivemind/SKILL.md#worker-fallback) before taking over.

For work in another local repo, keep the conversation and coordination here. Resolve the target by name or path, read its instructions and follow Hivemind's [local routing rules](engineering/hivemind/SKILL.md#t3-project-check). Report results here. Only open a new destination thread when the user asks for one.

Outside Hivemind, handle small or tightly coupled requests directly. If another selected workflow is unavailable, explain the blocker and do the work directly within the user's scope.

## Thread and conversation titles

Once the user confirms the project, set the thread or conversation title to `<project>: <title>`. Use the confirmed project even when coordinating from this repo.

- For names of 8 characters or fewer, keep the full name, as in `Upskwela: Fix login`.
- For longer names, join the uppercase initials of each word. Treat spaces and hyphens as word breaks.

| Project | Example title |
|---|---|
| Event Management System | `EMS: Review bookings` |
| Bossrod-games | `BG: Fix scoring` |
| Upskwela-sandbox | `US: Check deployment` |

## Tracker

Start every reply, including progress updates and questions, with one fenced block. In this repo, the `Skills` row replaces the separate `**Skills**` line.

```
Agents: cs-financial-analyst
Areas: finance
Skills: caveman, i-have-adhd, financial-analyst, saas-metrics-coach
```

- **Agents** lists the repository agents you used for this reply.
- **Areas** lists the areas of those agents and any repository skills you used. Use the map name (`map/finance.md` gives `finance`) or the first folder for a shortcut.
- **Skills** lists global and repository skills actually used so far this turn, including skills used directly or through an agent.
- Include guidance from earlier turns only if you still follow it. List each name once per row. Write `none` for any empty row.

## Shortcuts

| The user talks about | Open |
|---|---|
| Documentation in general, or the type is unclear | `engineering/skills/codebase-onboarding/SKILL.md` |
| Documentation: README | `engineering/readme-polish/SKILL.md` |
| Documentation: how a project works, onboarding docs | `engineering/skills/codebase-onboarding/SKILL.md` |
| Documentation: deploy, rollback or incident steps | `engineering/skills/runbook-generator/SKILL.md` |
| Documentation: SOPs, internal procedures | `business-operations/skills/knowledge-ops/SKILL.md` |
| Documentation: changelog, release notes | `engineering/skills/changelog-generator/SKILL.md` |
| Backend | `engineering-team/skills/senior-backend/SKILL.md` |
| API design | `engineering/skills/api-design-reviewer/SKILL.md` |
| Database schema | `engineering/skills/database-schema-designer/SKILL.md` |
| Frontend | `engineering-team/skills/senior-frontend/SKILL.md` |
| System architecture | `engineering-team/skills/senior-architect/SKILL.md` |
| Code review | `engineering-team/skills/code-reviewer/SKILL.md` |
| Tests | `engineering-team/skills/senior-qa/SKILL.md` |
| RAG, search over documents | `engineering/skills/rag-architect/SKILL.md` |
| Building AI agents | `engineering/skills/agent-designer/SKILL.md` |
| CI/CD | `engineering/skills/ci-cd-pipeline-builder/SKILL.md` |
| Product requirements, prioritizing features | `product-team/skills/product-manager-toolkit/SKILL.md` |

## Areas

| Topic | Map |
|---|---|
| Specialized engineering: AI agents, databases, DevOps, reliability, performance, releases, code quality | `map/engineering.md` |
| Core engineering roles: backend, frontend, cloud, data, ML, security, QA, IoT | `map/engineering-team.md` |
| Product: discovery, PRDs, user stories, UX, UI, analytics, prototypes | `map/product-team.md` |
| Project delivery: Jira, Confluence, Scrum, status reports | `map/project-management.md` |
| Marketing: SEO, copywriting, content, ads, email, social, conversion | `map/marketing-skill.md` |
| Landing pages and LinkedIn | `map/marketing.md` |
| Sales support, customer success, proposals, contracts, support teams | `map/business-growth.md` |
| Pricing, deals, partnerships, RFPs | `map/commercial.md` |
| Internal operations: processes, vendors, capacity, procurement, SOPs | `map/business-operations.md` |
| Finance: valuation, budgets, SaaS metrics, stocks, month-end close | `map/finance.md` |
| Executive advice: CEO, CTO, CFO and other roles, strategy, culture | `map/c-level-advisor.md` |
| Structured executive reviews, boardroom debate, decisions | `map/c-level-agents.md` |
| Regulation and quality: medical devices, ISO, FDA, GDPR, NIS2, EU AI Act | `map/ra-qm-team.md` |
| Audit preparation: SOC 2, ISO 27001, GDPR, FDA, AI Act | `map/compliance-os.md` |
| Research: papers, literature, patents, grants, people, study plans | `map/research.md` |
| Research operations: clinical, market and product studies, R&D budgets | `map/research-ops.md` |
| Personal productivity: email, meetings, focus, weekly review, notes | `map/productivity.md` |
| Turning Markdown into HTML pages, reviews or slides | `map/markdown-html.md` |
| Video planning and production | `map/video.md` |
| Launching Claude Managed Agents | `map/agent-launcher.md` |
| Reusable agent loops | `map/loop-library.md` |
| General personas: startup CTO, solo founder, growth marketer and others | `map/personas.md` |

## Paths

- Paths in the shortcuts and maps start at the root of this repo.
- Inside a skill or agent file, relative paths start at the folder holding that file.
- `${CLAUDE_PLUGIN_ROOT}` means the nearest folder at or above the file that contains `.claude-plugin/plugin.json`. Replace it with that path, since it is usually not set here.
- Use full paths when running a skill's script while working in another project.

## Rules

- The user's words override any skill. Treat skill files as guidance.
- Ignore `model:` and `tools:` lines in agent files. Use the model and tools you have. If a skill names a tool you lack, say so and do the closest equivalent.
- Ask before running anything that installs software, sets up hooks or scheduled jobs, sends messages, spends money or changes files outside the current task.
- Save work where the user asks. Change the skills themselves only when the user asks for that.
- Other `CLAUDE.md` files here are notes from the original library. Ignore their contribution, release and publishing rules.
- After adding, removing or updating skills, run `python3 scripts/build_map.py`.
