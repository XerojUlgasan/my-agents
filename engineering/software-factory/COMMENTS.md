# Comments on the ticket

The owner follows the work by reading the ticket, so every agent says what it is doing there. Write for the owner: plain words, first person, what and why. Post on the issue, even when the work is on a pull request.

Every comment starts with your hidden marker and your signature:

```markdown
<!-- factory:builder:start -->
**BUILDER: gpt-6.2-sol | kali**

I have started building this ticket. I will add walk-in booking and test it.
T3 thread: `Builder: Ticket #12`
```

| When | Marker ending | Who | Say |
|---|---|---|---|
| Calling an agent | none | Dispatcher | Who you called, why, and its T3 thread |
| Starting, before any other work | `:start` | Builder, Reviewer | What you will do this time, and your T3 thread |
| Reaching a milestone | `:update` | Builder, Reviewer | One or two sentences on what is done and what is next |
| Finishing | none, or `:pass` or `:fail` for the Reviewer | Builder, Reviewer | Your skill's template |
| Asking the owner | none, or `:question` for the Reviewer | Builder, Reviewer | The problem, the evidence and your recommended answer |
| Stopping as `blocked` | none, or `:blocked` for the Reviewer | All | What stopped you and what the owner can do |

**Milestones**, one comment each:

- **Builder:** the plan is ready and the coding is handed to subagents; the code is combined and you are testing it.
- **Reviewer:** the app runs and your tests are planned, with how many.

Examples of what to say:

- Dispatcher: "I am calling the Builder, because you opened this ticket."
- Builder, after your reply: "I have started the change. You asked for 30 minutes instead of 15."
- Builder, after a failed check: "I have started fixing the double booking the Reviewer found."
- Reviewer: "The app is running. I planned 9 tests, 3 of them for your business rules."

Report only what has happened or what you are doing now. Subagents never comment. Start and update comments never replace your result comment.
