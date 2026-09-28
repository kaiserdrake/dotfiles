---
name: Changelog Message
interaction: chat
description: Generate a git commit message (Changelog-trailer format) from the staged diff. Does not run `git commit` itself.
opts:
  alias: changelog
  auto_submit: true
  intro_message: "⏳ Waiting for response..."
---

## user

Write a commit message for the change with commitizen-changelog convention. Keep the title under 50 characters and wrap message at 72 characters. Title should only contain the subject without tag or category markers (e.g. `tag:` in the beginning). List the changes in the body of the commit message. use `-` as list indicator. Items in the list should only contain the changes itself without category marker (e.g. `feature:` in the beginning). Use the following categories sorted by priority: feature, bugfix, removed, security, performance, docs, other. Addition in general are considered features, while cosmetic changes are considered other. Format as a gitcommit code block. Add a commit git trailer with `Changelog: <category>` as the last entry after a newline. Multiple categories in the trailer `Changelog` are allowed, separated by commas.

Here's the staged diff:

```diff
${changelog.diff}
```
