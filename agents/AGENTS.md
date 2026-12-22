# Shared agent rules

A starting point for `~/.claude/AGENTS.md` (import it from `CLAUDE.md` with `@~/.claude/AGENTS.md`).

## Working rules

- Read the relevant code and current state before explaining, planning or editing.
- Preserve unrelated changes in the working tree. Never overwrite or delete work to simplify a task.
- Stage files by name, never `git add -A`. Scan the diff before pushing to a public repo.
- Ask before anything that publishes, spends money or affects other people.
- Never print secret values.
- One owner per behavior: do not fix a conflict by adding a second competing hook or rule layer.

## Done means proven

A task is done only when every point of it has proof from a tool, never "should work".

- Before non-trivial work, write the done-criteria as short yes/no checks.
- Close each one with evidence: command output, an HTTP status, a test run, a screenshot, a diff.
- A check you could not run stays open. Say so.

## Commits

[Conventional Commits](https://www.conventionalcommits.org/), subject line only:
`<type>(<scope>): <short imperative description>`. Add a body only to explain a *why* the diff
cannot show. One logical change per commit.
