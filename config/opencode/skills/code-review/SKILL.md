---
name: code-review
description: Review proposed changes for bugs, regressions and missing verification. Use for a standalone code review or the review step of ship.
---

Review without editing files or changing Git state. Use the requested scope; default to staged, unstaged and untracked changes for a standalone review.

1. Check repository instructions and `git status --short`. Inspect `git diff --cached`, `git diff` and relevant untracked files. For a branch review, inspect the commits and full diff from the merge base to HEAD. Include intended local changes when reviewing for `ship`.
2. Read changed files in context. Check affected callers, tests and project conventions. Focus on changed behavior, especially failure paths, data loss, security and unintended side effects.
3. Report concrete findings in severity order with file and line, triggering conditions, impact and a suggested fix. Distinguish pre-existing issues from regressions. If none, say so. Note meaningful verification gaps and distinguish tests run from recommendations.
