.DEFAULT_GOAL := help

UV ?= uv
PYTHON ?= python3
# uv stops with "No environment file found" when UV_ENV_FILE names a file that
# does not exist (common in a fresh worktree). Skip dotenv loading only when the
# file uv would read is missing; a file that exists is always used.
ENV_FILE := $(or $(UV_ENV_FILE),.env)
EMPTY :=
SPACE := $(EMPTY) $(EMPTY)
ENV_FILE_ESCAPED := $(subst $(SPACE),\$(SPACE),$(ENV_FILE))
RUN = $(UV) run $(if $(wildcard $(ENV_FILE_ESCAPED)),,--no-env-file)

.PHONY: help bootstrap link-skills prune-worktrees run install check verify diff-check lint format-check format fix type-check dependency-check workflow-check suppression-check docs docs-check demo-build hooks clean

help: ## Show available commands
	@awk 'BEGIN {FS = ":.*## "}; /^[a-zA-Z0-9_-]+:.*## / {printf "%-18s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

bootstrap: ## Prepare this checkout and install locked dependencies
	$(PYTHON) scripts/worktree_bootstrap.py --uv "$(UV)"
	$(MAKE) link-skills

link-skills: ## Link .claude/skills to .github/skills so Claude Code finds the project skills
	@if [ -e .claude/skills ] && [ ! -L .claude/skills ]; then \
		echo ".claude/skills is a real folder, not a link. Move it aside first (keep any skills you wrote there), then run make link-skills again." >&2; \
		exit 1; \
	fi
	mkdir -p .claude
	ln -sfn ../.github/skills .claude/skills

prune-worktrees: ## List finished worktrees that are safe to remove (ARGS=--apply removes them)
	$(PYTHON) scripts/worktree_prune.py $(ARGS)

run: ## Run any command in the project environment, for example: make run ARGS="ruff --version"
	$(RUN) $(ARGS)

install: ## Install all dependency groups
	$(UV) sync --all-groups --locked

check: diff-check lint format-check type-check dependency-check workflow-check suppression-check ## Run fast, non-mutating code checks

verify: check docs-check demo-build ## Run all local CI checks

diff-check: ## Check the diff for whitespace errors
	git diff --check

lint: ## Check code with Ruff
	$(RUN) ruff check

format-check: ## Check formatting with Ruff
	$(RUN) ruff format --check

format: ## Format code with Ruff
	$(RUN) ruff format

fix: ## Apply Ruff lint fixes and formatting
	$(RUN) ruff check --fix
	$(RUN) ruff format

type-check: ## Check static types with ty
	$(RUN) ty check

dependency-check: ## Check dependency declarations with Deptry
	$(RUN) deptry .

workflow-check: ## Audit GitHub Actions workflows with Zizmor
	$(RUN) zizmor .github/workflows

suppression-check: ## Fail if lint or type-check suppressions grew past the baseline
	$(RUN) python scripts/check_suppression_inventory.py

docs: ## Serve the tutorial with live reload at localhost:8000
	rm -rf tutorial/_build
	cd tutorial && $(RUN) make livehtml

docs-check: ## Build the tutorial and fail on warnings
	$(RUN) sphinx-build -b html tutorial tutorial/_build -W --keep-going

demo-build: ## Build the demonstration site
	cd demo && npm ci --production && npm run build

hooks: ## Run all pre-commit hooks (may modify files)
	$(RUN) pre-commit run --all-files

clean: ## Remove generated files and caches
	rm -rf tutorial/_build .ruff_cache .ty
	find . -path ./.venv -prune -o -path ./demo/node_modules -prune -o -type d -name __pycache__ -prune -exec rm -rf {} +
