---
name: quick-ship
description: Use only when the user explicitly invokes /quick-ship for a small, low-risk change. Request one approval for the complete GitHub workflow.
---

Treat arguments as scope, never as approval. Use `code-review` for review. Follow the single approval below instead of invoking the separately gated commit, push, pull-request or merge workflows. Never infer quick-ship approval from another command.

### Review before changing Git state

1. Identify the repository, remote and actual default branch. Verify authenticated GitHub access, merge commit support and branch rules. Stop for ambiguous targets, an in-progress Git operation, a required merge queue or automatic branch deletion. Never change repository settings.
2. Start from the current published default tip. Verify local HEAD and the local default branch both match that SHA, even if a previously merged feature branch is checked out. Choose a fresh local and remote task branch following repository conventions. Stop if it already exists or has an open PR. Never publish existing branch commits.
3. Load `code-review`. Inspect staged, unstaged and untracked files, including their full contents. Require one small, low-risk logical change covering the entire pending diff. Stop for unrelated edits, secrets, unresolved findings, ambiguous scope, or changes needing broader review. Suggest `/ship` for complex work. Never stash or discard edits to qualify.
4. Run applicable project checks. Stop on failure or unexpected changes. Record the base SHA, exact paths, file modes and reviewed content (including additions and deletions) for comparison before each action.

### One approval

Show **Quick ship plan** with the repository, base branch and SHA, proposed branch and upstream, complete small diff, exact Conventional Commit message, ready PR title and full body, checks and results. Explicitly list the actions: create branch, commit once, push, open PR, merge by merge commit if eligible, then fast-forward the local default branch. Keep both feature branches.

Use a single-choice `question` titled **Quick ship plan**: **Approve all**, **Revise plan**, **Cancel**. If unavailable, ask in chat. Only explicit approval of the complete displayed plan authorizes these actions. Revise and re-present any changed plan. Stop on cancellation or ambiguity.

### Execute only the approved plan

Recheck the expected state before each action. Stop on drift, failed or unavailable checks, unexpected prompts or uncertain results. Report completed steps, remaining work and any published URLs. Never reuse approval after stopping, bypass protections, force-push, enable auto-merge, enqueue, retry blindly or delete branches.

1. Verify the base, index and worktree still match review. Create the approved branch from the approved SHA. Stage only explicit approved paths. Inspect the entire staged diff against the plan, run `git diff --cached --check`, then commit once. Verify the parent, message and complete committed diff, record the new head SHA and require a clean worktree.
2. Confirm the destination branch is still absent and base unchanged. Push only that branch with upstream tracking. Verify the published head SHA.
3. Recheck for duplicate PRs. Create the approved PR using explicit repository, head, base, title and literal body. Verify its URL, identity, revisions, single commit and full diff.
4. Immediately before merging, verify the same open, ready PR, approved revisions, merge settings, conflict-free status, required reviews and CI. Distinguish no configured checks from missing results. Stop for pending, failed or unknown checks, changes requested, missing required approvals or any restriction. Leave the PR open and suggest `/merge` later. Otherwise use `gh api --method PUT repos/OWNER/REPO/pulls/NUMBER/merge -f merge_method=merge -f sha=VERIFIED_HEAD_SHA` with the verified values.
5. Verify GitHub reports the PR merged. Fetch the matching base and verify the merge SHA is reachable. Only with a clean worktree, unchanged local base and no operation in progress, switch to the local default branch and fast-forward only to the verified remote base. Report the commit, PR URL, merge SHA and local sync status.
