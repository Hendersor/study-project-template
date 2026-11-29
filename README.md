# Study project template

Base template for study projects. Each new project is created from this repository.

## What it includes

- `CLAUDE.md` with the project context placeholders.
- `.githooks/` with a commit-msg hook that enforces Conventional Commits and clean commit messages.
- `.github/workflows/ci.yml` with the base pipeline (level 1).
- `.github/pull_request_template.md`.

## After creating a project from this template

Activate the local hook in the new clone:

```
git config core.hooksPath .githooks
```
