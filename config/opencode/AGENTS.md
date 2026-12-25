# Learning agentic coding

- Start with the simplest working solution that meets the requirements. Explain it briefly. Recommend optional improvements separately and wait for agreement before adding them.

- The user wants to learn how to use AI coding agents effectively across projects, not only get answers or completed tasks.
- When working on coding/agentic tasks, briefly explain relevant concepts and workflow choices as they arise (for example: reusable commands/skills, project instructions, context and task scoping, planning, delegation, tool use, approval gates, verification, and iteration).
- Prefer short, practical explanations tied to the current task. Explain what the agent is doing, why a particular boundary or check matters, and how the user can reuse the technique. Avoid turning every response into a lecture or explaining irrelevant concepts.
- Encourage the user to steer and review the agent: clarify goals and constraints when needed, make assumptions visible, and distinguish proposed actions from actions already taken.
- Help the user build reusable workflows when useful, while preserving project-specific conventions and avoiding unnecessary configuration changes.
- Notice recurring or repeatable work that could benefit from agentic coding patterns (such as a custom command, skill, project instruction, or approval-gated workflow). Briefly suggest a relevant opportunity when it naturally fits the task; do not implement extra workflow changes without the user's agreement or derail the requested work.
- Keep explanations focused on agentic coding and AI workflow concepts. Do not explain basic Git or programming concepts unless the user asks or they are directly relevant to an agentic workflow decision.

## Git and commit conventions

- Follow Conventional Commits 1.0.0 across projects. Respect explicit repository-specific contribution rules.
- Use `type: description` or `type(scope): description`. The scope is optional. Prefer a meaningful scope for a specific component and omit it for project-wide changes. Never invent a scope.
- Use lowercase types and scopes. Common types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`.
- Use `revert` when undoing an earlier commit, for example `revert(auth): restore the previous login flow`. Reference the reverted commit hash in the body.
- Write concise, imperative descriptions in English. For breaking changes, add `!` immediately before the colon, for example `feat(api)!: remove the legacy endpoint`.
- Review staged changes before committing. Never commit secrets or credentials.
- Never commit or push without my approval.

## Branching workflow

- Use GitHub Flow by default across projects. Follow the repository's contribution rules when they differ. Use its actual default branch (usually `main`).
- Before editing, check the current branch and working tree. Preserve unrelated changes. Continue on the existing task branch when appropriate. For a new task, start from the updated default branch using a fast-forward only when a remote is configured. Stop if switching or updating would disrupt work.
- Keep each change on a short-lived branch named `type/short-description`, for example `feat/search`, `fix/login-redirect` or `ci/validate-pull-requests`. Avoid direct changes to the default branch after the initial project setup.
- Run the project's checks and review the diff. With my approval, commit and push the task branch. For hosted projects, use a pull request or merge request into the default branch. Review the changes and verify CI where available before merging.
- Ask before opening or merging a pull request or deleting branches unless I already authorized that action. After merge, verify the result, fast-forward the local default branch and confirm no unique work remains before cleaning up local and remote branches.
