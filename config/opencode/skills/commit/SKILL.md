---
name: commit
description: Use when asked to plan or create Git commits. Group changes by purpose and request approval before staging or committing.
---

### Review and propose

1. Inspect `git status --short`, both staged and unstaged diffs, and relevant untracked files. For a named task, include only changes clearly related to it. If scope is ambiguous, ask before proceeding.
2. Group the in-scope changes by purpose. Default to **one commit per logical change**: keep dependent changes together and separate changes that can be reviewed or reverted independently. `all` means review the entire worktree for a commit plan; it does not mean squash everything into one commit. Propose a single commit only if the changes form one logical unit or I explicitly ask for one.
3. Show the full plan in chat before asking for approval. Use a compact, single-column layout:
   - Start with **Commit plan** · N commits · M files. Count distinct files included in the plan. For multi-commit plans that span several screens, list the commit messages together here before the file details.
   - Start each commit section with a Markdown horizontal rule (`---`) on its own line, with a blank line on either side. Follow it with a numbered heading (`### Commit 1`, `### Commit 2`, etc.) and a blank line before the details. Use two explicit labels on separate lines: **Commit message:** followed by the exact proposed message in code formatting, then **Files to commit:** followed by the file list.
   - Start each file bullet with its exact repository-relative path, followed by its status in parentheses: *new file*, *modified*, *deleted*, or *renamed*. Briefly describe the existing change, for example: `README.md` (modified) — now links to the deadlines view. For renames, show `old path` → `new path`. If only part of a file is included, specify exactly which changes the commit will record.
   - Add **Review note:** under the affected commit only for a concrete risk, uncertainty, or staging conflict. End with **Left out:** only if files or edits will remain uncommitted; name them explicitly.
4. Use a single-choice **Commit plan** prompt with the number of proposed commits in the question and three options: **Approve plan** (create all listed commits in order), **Revise plan** (ask what to change, then show the revised plan and request approval again), and **Cancel** (stop). One **Approve plan** selection is explicit approval for the entire displayed plan; do not ask again for each commit. If the interactive prompt is unavailable, ask in chat: `Approve this commit plan? [y] Yes · [n] No, cancel · [c] Change the plan`. Accept the letters case-insensitively: `y` approves the displayed plan, `n` stops, and `c` follows the revision flow. Dismissal, no answer, or an ambiguous answer is not approval. Do not stage, unstage, commit, amend, reset, or otherwise alter Git state during review. If I only want advice or proposed messages, skip the approval prompt and stop after providing them.

### Execute the approved plan

1. Recheck the index and the approved changes before acting. If the approved content has changed, or existing staged changes would mix commits or include unapproved work, stop and report the discrepancy. Do not unstage existing work without separate approval.
2. Work through the approved groups in order. Stage only the current group's exact paths or approved hunks, using explicit paths. Never use `git add .` or `git add -A`. Inspect the entire staged diff before each commit and verify it matches that group's approved changes. If it differs, stop and report the discrepancy before creating that commit.
3. Create each commit with its approved message. If any step fails, stop and report which commits were created and what remains staged. Do not combine groups, rewrite history, or push.
4. Report each commit hash and message, then run `git status --short` to show what remains. Do not clean up or include remaining changes unless I ask.
