---
name: merge
description: Use for an explicit GitHub PR merge request or the optional final step of /ship. Require fresh approval for the verified PR.
---

### Check the PR

1. Use the supplied PR URL or number, or resolve the current branch's open PR. Confirm the repository, head owner, branch and base. Ask if ambiguous. Use authenticated GitHub data. If already merged, report the result and stop.
2. Inspect the full diff and commits. Record the base and head SHAs. For `/ship`, require the same repository, branches and revisions reviewed earlier. If anything changed, stop for renewed review. For standalone use, load `code-review` for the PR diff. Stop on unresolved findings.
3. Confirm the PR is open, ready, conflict-free and eligible for a merge commit. Check GitHub's merge status, review decision, required checks and CI results. Stop for missing required approvals, requested changes, pending or failed checks, unknown eligibility, branch restrictions or a required merge queue. Distinguish no checks configured from unavailable results. Never bypass rules, enqueue or enable auto-merge.

### Request approval

Show **Merge plan**: PR link and title, exact head → base with SHAs, commits, CI and review status, and merge commit strategy. Disclose any repository setting that automatically deletes merged branches. Prior approvals never authorize merging.

Use a single-choice `question` titled **Merge plan**: **Merge** (create the displayed merge commit), **Leave open** (finish without merging), or **Cancel** (stop). If unavailable, ask in chat. Only explicit approval of this plan permits the merge.

### Merge and verify

1. Recheck the PR identity, both SHAs and all eligibility checks immediately before acting. Stop if anything changed. Use `gh api --method PUT repos/OWNER/REPO/pulls/NUMBER/merge -f merge_method=merge -f sha=APPROVED_HEAD_SHA` with the approved values. Never force a merge. If the result is uncertain, inspect the PR before any retry.
2. Verify GitHub reports the PR merged and record the merge SHA. Fetch the matching base remote and verify the merge commit is reachable from the remote base. Report the PR URL, commit and any verification failure.
3. Only in the matching local repository, with a clean working tree and no operation in progress, switch to the verified local base and fast-forward only from its matching remote branch. Otherwise leave local work intact and explain what remains. Never stash, reset or discard work.
4. After successful sync, check for unique commits on each remaining feature branch before offering cleanup. Require separate explicit approval naming the exact local or remote branches before deletion. Never force-delete.
