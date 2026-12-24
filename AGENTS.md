# Agent Guide

This repository holds a tutorial, "First Visual Story", and the demonstration
site it teaches readers to build.

## Repository structure

- `tutorial/`: The Sphinx and Markdown source of the tutorial.
- `demo/`: The demonstration site (Node and Baker) that students build along with the tutorial.
- `data/`: Sample data used by the tutorial.
- `scripts/`: Development helpers (worktree setup, suppression check).
- `pyproject.toml`: Python dependencies and tool settings (managed with uv).
- `Makefile`: Common development and verification commands.

## Hands off the teaching material

Students follow this tutorial step by step, so never change the tutorial text,
the code samples students are meant to type, or the commands it teaches unless
the user asks. Linters and formatters are configured to skip `tutorial/*.md`,
`demo/` and `data/`. Do not remove those exclusions to make a check pass.

## Development workflow

```sh
make bootstrap  # install locked dependencies
make check      # fast, non-mutating lint, format, type and workflow checks
make verify     # full local CI suite: checks, strict tutorial build, demo build
make docs       # live preview of the tutorial at localhost:8000
```

Use `make fix` or `make format` only when changes to source files are
intended. `make hooks` may also modify files.

### Lint and type suppressions

`make check` includes `make suppression-check`. It compares every `# noqa`,
`# ty: ignore[...]` and `# type: ignore` comment in the Python files with
`scripts/suppression_baseline.json` and fails when they differ. Never add a
suppression just to make a check pass. Fix the code first. If one is truly
needed, name the rule and write the reason after it, for example
`# noqa: S603 - fixed argument list`.

### Agent skills

Skills live in `.github/skills/<name>/SKILL.md`. Run `make link-skills` (also
part of `make bootstrap`) to link `.claude/skills` to that folder.

## Deployments

Pushing to `main` publishes two things: the tutorial is uploaded to the
palewi.re docs bucket on Amazon S3, and the demonstration site is deployed to
GitHub Pages. Never deploy, dispatch those workflows, or change their
credentials without explicit approval from a person. Do not edit these
workflows except for safe hardening.

## Worktrees and parallel agents

Start new work from the remote copy of `main`:

```sh
git fetch origin main
git worktree add -b my-branch ../my-repo-my-branch origin/main
cd ../my-repo-my-branch
make bootstrap
```

- Never branch from local `main`. It goes stale.
- Edit only the current checkout. Give each agent its own worktree.
- Do not run `git stash`, `git reset`, `git clean`, or `git checkout -- .` in a
  checkout another session may be using. Make a temporary WIP commit instead.
- Edit files with the editor tools, not `sed -i`.
- After a pull request merges, remove its worktree and local branch.
  `make prune-worktrees` lists what is safe to remove.

## Change guidelines

- Keep the tutorial, the demo and the sample data in step.
- Write Google-style docstrings for every Python function, including private
  ones, listing arguments, returns and raises, with an `Examples` section.
- Never commit `.env` files, virtual environments, build output or credentials.
