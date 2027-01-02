# Ticket labels

The standard for every repository the factory works on. Labels go on the issue only, because labels on the pull request as well could disagree.

## Status

An issue has exactly one status label. Replace the old one in the same command that adds the new one.

| Label | Meaning | Added by | Waiting for | Color |
|---|---|---|---|---|
| `new` | Ready for the factory | Owner | Dispatcher | `1D76DB` |
| `needs-info` | An agent has a question | Any agent | Owner | `F2994A` |
| `building` | Builder is working | Dispatcher | Builder | `8250DF` |
| `needs-review` | The pull request is ready to test | Builder | Dispatcher | `1D76DB` |
| `reviewing` | Reviewer is working | Dispatcher | Reviewer | `8250DF` |
| `needs-fix` | Reviewer found a problem | Reviewer | Dispatcher | `1D76DB` |
| `ready-to-merge` | Every check passed | Reviewer | Owner | `2DA44E` |
| `blocked` | Stuck until the owner helps | Any agent | Owner | `CF222E` |

`building` and `reviewing` are the **working labels**. An agent replaces its own working label when it finishes or stops.

The owner may set any status label to restart or redirect a ticket. Removing the status label pauses it, as long as no agent is working on it. An agent may put back a label the owner had set.

## Extra

| Label | Meaning | Added by | Color |
|---|---|---|---|
| `bug` | Something is broken, so a failing test comes first | Owner | `D73A4A` |
| `urgent` | Goes before other waiting tickets | Owner | `B60205` |

## Create them

Ask the owner first. A label that already exists reports an error and stays as it is.

```bash
R=OWNER/REPO
while IFS='|' read -r name color text; do
  gh label create "$name" --repo "$R" --color "$color" --description "$text"
done <<'LABELS'
new|1D76DB|Ready for the factory
needs-info|F2994A|An agent has a question for the owner
building|8250DF|Builder is working
needs-review|1D76DB|The pull request is ready to test
reviewing|8250DF|Reviewer is working
needs-fix|1D76DB|Reviewer found a problem
ready-to-merge|2DA44E|Every check passed, owner can merge
blocked|CF222E|Stuck until the owner helps
bug|D73A4A|Something is broken
urgent|B60205|Goes before other waiting tickets
LABELS
```
