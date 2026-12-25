---
name: pull-request
description: Use when asked to draft or open a GitHub pull request. Review the published changes and request approval before opening it.
---

### Prepare the proposal

1. Inspect the working tree, branch, upstream and remotes. Identify the head repository and branch, including the fork owner if applicable. Use the requested base or the target repository's actual default branch. Ask if the target is unclear. Never commit, push, change remotes or merge as part of this workflow.
2. Verify the published head matches local HEAD and check for an existing open PR from that head to the proposed base. If one exists, link it and stop. Flag uncommitted changes as excluded. If the branch is unpublished, out of sync or GitHub checks are unavailable, continue only with a clearly labeled local proposal using known revisions.
3. Review all commits and the full diff from the merge base using current base and head revisions. Follow repository contribution rules and PR templates. Write a concise title and explain the purpose, changes and verification. Distinguish checks actually run from suggested checks.
4. If the diff is empty, explain and stop. Otherwise show **PR plan** with the exact `owner/repo:head` → `owner/repo:base`, draft or ready status, commits, proposed title and full body. Default to ready for review unless a draft PR was requested. For text-only requests, local proposals or unavailable authentication, flag any unverified details and stop here.

### Open only after approval

1. Use a single-choice `question` titled **PR plan**: **Approve PR** (open exactly this PR), **Revise plan** (ask what to change, then present the revision for approval), or **Cancel** (stop). If unavailable, ask in chat. Only explicit approval authorizes creation. Approval to commit or push is separate.
2. Recheck the remote base and head revisions, destination and existing PRs. If anything changed, stop and review again before requesting fresh approval. If a PR now exists, return its URL instead.
3. Create only the approved PR using an authenticated GitHub integration or `gh pr create` with explicit repository, base, published head, title, body and approved draft status. Pass the body as literal text. Verify the resulting PR's branches and status, then report its URL. If creation is uncertain, check for an existing PR before retrying. Never enable auto-merge.
