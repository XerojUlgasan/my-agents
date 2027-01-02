# GitHub commands

Replace `OWNER/REPO`, `N` (issue) and `P` (pull request). Times are UTC.

```bash
# Open tickets
gh issue list --repo OWNER/REPO --state open --limit 200 --json number,title,labels,createdAt,author

# Closed tickets with an agent still running
gh issue list --repo OWNER/REPO --state closed --search 'label:building,reviewing' --json number,labels

# Comments. "edited" is later than "at" when a comment was changed
gh api repos/OWNER/REPO/issues/N/comments --paginate -q '.[] | {by: .user.login, at: .created_at, edited: .updated_at, url: .html_url, body}'

# Who added each label, and when
gh api repos/OWNER/REPO/issues/N/timeline --paginate -q '.[] | select(.event=="labeled") | {label: .label.name, by: .actor.login, at: .created_at}'

# Pull request comments, reviews and line comments
gh api repos/OWNER/REPO/issues/P/comments --paginate -q '.[] | {by: .user.login, at: .created_at, url: .html_url, body}'
gh api repos/OWNER/REPO/pulls/P/reviews --paginate -q '.[] | {by: .user.login, at: .submitted_at, state, url: .html_url, body}'
gh api repos/OWNER/REPO/pulls/P/comments --paginate -q '.[] | {by: .user.login, at: .created_at, url: .html_url, body}'

# Change the status label
gh issue edit N --repo OWNER/REPO --remove-label OLD --add-label NEW
```

The ticket's pull request, its author ("Code written by") and the builder's machine are in the latest `<!-- factory:builder -->` comment that has a `Pull request:` line.
