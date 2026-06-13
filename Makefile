.PHONY: claude br pr help

help: ## Show available targets
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-12s\033[0m %s\n", $$1, $$2}'

claude: ## Run Claude Code with permission prompts skipped
	@claude --dangerously-skip-permissions

br: ## Create a feature branch: make br <branchname> (prompts if omitted)
	@name="$(filter-out $@,$(MAKECMDGOALS))"; \
	if [ -z "$$name" ]; then \
		printf "Branch name: feature/"; read name; \
	fi; \
	test -n "$$name" || { echo "Aborted: no branch name given"; exit 1; }; \
	git checkout -b "feature/$$name"

# Swallow the extra word in `make br <branchname>` so it isn't treated as a target
%:
	@:

pr: ## Pre-commit: stage, run checks, and prepare a commit
	@git add -A
	@git status
