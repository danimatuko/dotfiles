---
name: quick-ship
description: Only for explicit /quick-ship requests. One approval covers a small change through merge, local sync and cleanup of the new branch.
---

Treat arguments as scope, never approval. Load `code-review` only. Do not invoke `/ship` or the separately gated Git skills, or request another confirmation after approval.

### Review

1. Identify the repository, remote and actual default branch. Verify GitHub authentication, permissions, merge commit support, branch rules and automatic deletion settings. Stop for an ambiguous target, required merge queue or Git operation in progress.
2. Fetch the published default tip and record its SHA. Local default may be behind but must fast-forward safely. Require the current HEAD to be an ancestor of or equal to the published tip. Choose a fresh task branch following repository conventions. Check local and remote refs, worktrees and existing PRs. Never reuse or delete a pre-existing branch.
3. Review staged, unstaged and untracked changes. Select one small, low-risk change from the request or clear conversation context. List unrelated paths separately; preserve their contents and staged state. Stop for ambiguous scope, mixed purposes within a selected file, secrets, unresolved findings or changes needing broader review. Never stash, reset or discard work.
4. Record exact selected paths, modes and contents plus the excluded worktree and index state. Check incoming changes against all local edits, including untracked paths. Stop for overlap or unsafe switching. Review the proposed diff against the published tip. Run applicable checks and disclose any gaps; repeat on the updated base before committing if it changed locally.

### One decision

Show **Quick ship plan**: repository, base and SHA, exact new branch and upstream, complete scoped diff, excluded paths, checks, exact Conventional Commit message, ready PR title and full body. List every action: fast-forward local default, create branch, commit once, push, open PR, merge by merge commit, sync default, and delete **only** the named new local and remote branches after verification. Name both refs explicitly and disclose any GitHub automatic deletion.

Use one single-choice `question` titled **Quick ship plan**: **Approve all**, **Revise plan**, **Cancel**. If unavailable ask in chat. Only **Approve all** or explicit approval of the entire displayed plan authorizes execution, including cleanup. Present a revised plan for approval only if requested. Stop on cancellation or ambiguity.

### Execute without further approval prompts

Recheck expected state before each action. Stop on drift, failed checks, unavailable verification or uncertain results. Report progress and remaining work; approval expires on stopping. Never bypass protections, force-push, enable auto-merge, enqueue, retry blindly or force-delete.

1. Verify the approved base and local snapshots. Fast-forward the local default without disturbing edits. For a default branch not checked out anywhere, a non-forced local fetch refspec can advance it without switching. Create the new branch from the approved SHA. Verify all local edits survived.
2. Stage only explicit approved paths. Inspect the full index, verify excluded entries are unchanged, compare the scoped staged diff with the plan and run `git diff --cached --check -- <paths>`. Verify selected working files match the index. Commit with `git commit --only -m <message> -- <paths>` so unrelated staged files stay staged. Verify the parent, message, complete commit diff, clean selected paths and unchanged exclusions. Record the head SHA.
3. Verify the remote branch is still absent and base unchanged. Push only the new branch with upstream tracking. Verify the published SHA. Recheck for duplicate PRs. Open the approved PR with explicit repository, head, base, title and literal body. Verify its URL, revisions, single commit and full diff.
4. Verify the same open, ready PR, both SHAs, conflict-free status, merge settings, reviews and CI. Distinguish no configured checks from missing results. For running CI, wait for completion within a bounded timeout. Stop on timeout, failed or unknown checks, requested changes, missing required reviews or restrictions. Leave the PR open and report why. Otherwise use `gh api --method PUT repos/OWNER/REPO/pulls/NUMBER/merge -f merge_method=merge -f sha=VERIFIED_HEAD_SHA` with the verified values.
5. Verify GitHub reports the PR merged. Fetch the base and verify the merge SHA and approved head are reachable. Check for overlapping incoming changes again. Fast-forward the local default to the verified remote tip and switch to it, preserving excluded work. Verify synchronization and exclusions before cleanup.
6. Confirm both task refs still point to the approved head and contain no unique commits. Skip a remote already deleted by GitHub. Delete only the approved remote task branch and its local counterpart (`git branch -d`). Stop if either moved or is in use. Verify deletion and report the commit, PR URL, merge SHA, sync, cleanup and preserved edits.
