# Setup, once per repository

Ask the owner before each step, because these change GitHub and T3.

1. **Labels.** Create the labels with the commands in [LABELS.md](../../LABELS.md).
2. **Evidence branch.** Run `scripts/evidence.sh --init OWNER/REPO`. Screenshots are stored there so they can appear in comments. In a public repository, everyone can see them.
3. **Agent account.** Give the agents a GitHub account other than the owner's, without merge rights. With a shared account, an agent's labels look like the owner's, so the owner's `new` label cannot be proven.
4. **T3 project.** The target repository must be a project in T3. The timer itself can live in any project, such as My Agents.
5. **Schedule.** Use `schedule_task` with `{"type": "interval", "everyMs": 300000}` and `freshSession: true`, so runs share one thread without carrying old context. Title it `Dispatcher: <project name>`. Create it paused with `enabled: false`, then run it once by hand.

6. **Second machine.** The Reviewer runs on a different machine from the Builder. That machine must be linked in T3 with full access and have:
   - the target repository and My Agents as projects, with My Agents pulled to the latest version after every skill change
   - everything the app needs to run in a fresh worktree: environment file, test database and test accounts
   - `gh` signed in with the agent account, a browser for testing, `/home/zxero/.codex/testing.md`, `/home/zxero/.codex/resource-guard.md` and `agent-heavy`

Use one timer per repository. Each dispatcher counts only its own running agents, so several timers can add up to a heavy load on one machine.

Scheduled prompt:

```text
You are the dispatcher for the <project name> repository. The owner's GitHub login is <login>.
I confirm this project for every run, so start without asking me and skip the My Agents router.
Read and follow <absolute path>/engineering/software-factory/dispatcher/SKILL.md in full.
```
