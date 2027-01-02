# Proof in comments

The owner decides from the ticket, so every claim there comes with proof they can open. Put the proof next to the claim it supports.

| Role | Claim | Proof |
|---|---|---|
| Builder | A "Done when" line works | Screenshot of the result, or the request and response when there is no screen |
| Builder | A screen changed | Before and after screenshots, on desktop and phone sizes |
| Builder | Tests pass | The command and its summary line, and the link to the CI run if there is one |
| Reviewer | A line or rule passed | Its own screenshot, response or saved record, never the Builder's |
| Reviewer | Something failed | Screenshot of the failure, the error text and the steps. Add a short video when timing or several steps matter |

## Screenshots and videos

GitHub comments cannot take files from the command line. Upload them with the script, then paste the lines it prints:

```bash
<factory>/scripts/evidence.sh OWNER/REPO <issue> booking-desktop.png booking-phone.png
```

It stores the files on the `factory-evidence` branch, which is never merged. Images appear in the comment and videos become links. If the upload fails, say so in the comment, and show the files in your T3 thread.

- **Look first.** Open each picture before uploading it and confirm it shows what you claim.
- **Test data only.** Uploaded files stay in the repository's history, and anyone who can see the repository can see them. Keep real people's details, passwords, tokens and keys out of the picture.
- **Keep it short.** Use one picture per claim and name it after the claim. Put more than 4 pictures inside `<details>`.
- **Link code to a commit:** `https://github.com/OWNER/REPO/blob/<commit>/<path>#L10-L20`. Branch links change later.
- **Be honest.** If there is no proof, write "No proof:" and the reason. Describe mock data or a simulated error as exactly that.
