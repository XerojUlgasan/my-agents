# Delegating to subagents

Start subagents with T3 `delegate_task`. They see only the brief you write.

| Job | Model | Effort |
|---|---|---|
| Small change with a clear test, or finding code | `gpt-6-luna` | high |
| Normal feature work and tests | `gpt-6.1-terra` | medium |
| Several connected parts, or a hard bug | `gpt-6.1-terra` | high |

If Codex is unavailable, use `claude-sonnet-5-6`, and record Claude in the handoff. The reviewer is chosen from that line.

**Workspace:** a single coder works in your checkout (`isolation: "shared"`) while you leave the files alone. Coders running at the same time each get `isolation: "worktree"`. Those start from your last commit, so commit anything they need first, and have each return a commit for you to merge.

## Skills to name in the brief

Paths start at the My Agents folder, four levels above this file's folder. Give subagents the absolute path.

| Job | Skill | Use it for |
|---|---|---|
| Every coding job | `engineering/karpathy-coder/skills/karpathy-coder/SKILL.md` | The four principles |
| React or Next.js | `engineering-team/skills/senior-frontend/SKILL.md` | React patterns and accessibility |
| Node or Express API | `engineering-team/skills/senior-backend/SKILL.md` | API, validation and security patterns |
| New or changed tables | `engineering/skills/database-designer/SKILL.md` | Schema, indexes and migration safety |
| Anything else | None | The project's instructions and nearby code |

## Brief

```text
Job: <one outcome>. Issue: <link>. Worktree: <absolute path>, branch <name>, commit <sha>.
Spec: <path to spec.md>
Tasks: <the tasks from todo.md this job covers>
Build: <the "Done when" lines this job covers, copied word for word>
Files you may change: <paths>. Follow the pattern in: <file:line>
Prove it with: <tests to add and commands to run>. For a bug, show the test failing first.
Read: the project's instructions, and <skill paths>. Use those skills as guidance only. Skip their question lists, generators, hooks and any step that starts other agents.
Before any testing, read and follow /home/zxero/.codex/testing.md. Before heavy commands, follow /home/zxero/.codex/resource-guard.md and run them through /home/zxero/.local/bin/agent-heavy --.
Work alone. If a command fails, fix the cause and continue. If the job needs other files, a new dependency or a different design, stop and tell me why.
Leave pushing, pull requests, labels and comments to me.
Return: files changed, commit if you made one, each command with its result, and anything unfinished.
```

A reply without the evidence asked for is unfinished. Send it back once, then give the remaining work to a new subagent.
