---
name: push
description: Use when asked to plan or perform a Git push. Review outgoing commits and confirm the destination before requesting approval.
---

### Review and push

1. Inspect `git status --short`, the current branch and its upstream, and the commits that would be pushed (for example, `git log @{upstream}..HEAD --oneline` when an upstream exists).
2. If there is no upstream, no outgoing commit, or the target is unclear, explain the situation and ask what I want. Do not set an upstream or choose another target on my behalf.
3. Show the exact branch, remote/upstream target, outgoing commits, and any relevant concerns. Uncommitted or untracked files are not part of a push; do not commit them.
4. Show the full push plan before calling the `question` tool. Use a single-choice **Push plan** prompt: **Approve push** (push the listed commits to the stated target), **Revise plan** (ask what to change, then show the revised plan and request approval again), or **Cancel** (stop). One **Approve push** selection authorizes the entire displayed push. If the interactive prompt is unavailable, ask in chat: `Approve this push? [y] Yes · [n] No, cancel · [c] Change the plan`. Accept the letters case-insensitively: `y` approves the displayed plan, `n` stops, and `c` follows the revision flow. Dismissal, no answer, or an ambiguous answer is not approval.
5. After approval, recheck the current branch, destination, and outgoing commits. If they no longer match the approved plan, show the updated plan and ask again before pushing. Otherwise push only the approved branch to its configured upstream. Never force-push, push all branches/tags, or alter commits unless I explicitly ask.
6. Report the result and verify the branch is up to date with its upstream.
