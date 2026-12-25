---
name: ship
description: Use only for /ship or an explicit request to run the full review-to-PR workflow.
---

Treat any supplied arguments as scope. Invoking this workflow grants no approval to publish or change Git state. Load each named skill when its step starts. Stop on a missing skill, failed check, cancellation, unclear scope or unresolved approval. Report what completed and what remains.

1. **Review** — Identify the feature branch, target repository and base. Stop on a detached HEAD or the default branch. Load `code-review` for the full proposed PR: committed branch changes plus intended local changes. Flag unrelated outgoing commits and stop if they would be published. Present findings and ask before fixing anything. After fixes, repeat review. Run the project's applicable checks and report any gaps.
2. **Commit** — If there are in-scope local changes, load `commit` for those changes only. Continue only after the approved plan succeeds. If the scope or reviewed content changes, return to review.
3. **Push** — Record the base SHA used for review and the reviewed head SHA. Compare the reviewed branch with its published counterpart. If unpublished or ahead, load `push` and obtain its own approval, including the destination for a first push. Stop on divergence or a branch behind its remote. Verify the published head matches the reviewed commit before proceeding.
4. **Pull request** — Load `pull-request` for the verified branch and base. Follow its separate approval process. Report the resulting URL, existing PR or unpublished proposal.
5. **Optional merge** — For a verified open, ready PR (new or existing), load `merge` with the PR URL and reviewed base and head SHAs. Require fresh merge approval. Stop at the PR if requested, if it is a draft or if only a proposal exists. If checks are pending, leave it open and suggest `/merge` later.

On a later invocation, inspect the current state again. Skip completed actions, and never reuse an earlier approval for a new action.
