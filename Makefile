APP := homebrew
BUMP ?=

.DEFAULT_GOAL := help

.PHONY: help validate fmt fmt-check lint build deploy migrate dev preview deps version clean release changelog

help: ## Show available targets
	@awk 'BEGIN {FS = ":.*##"} /^[a-zA-Z0-9_.-]+:.*##/ {printf "\033[36m%-18s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

version: ## Print the project version
	@python3 scripts/release.py --version

release: ## Prepare a patch, minor, or major release (make release BUMP=minor)
	@test -n "$(BUMP)" || { printf 'Usage: make release BUMP=patch|minor|major\n' >&2; exit 2; }
	@python3 scripts/release.py "$(BUMP)"

changelog: ## Create a missing CHANGELOG.md from Git tags and commit subjects
	@python3 scripts/release.py --bootstrap

NPM ?= npm
PRETTIER ?= npx --yes prettier@3.9.10
FORMAT_PATHS := "src/**/*.{ts,tsx,js,json,css,md}" "test/**/*.mjs" "*.{json,md}"

.PHONY: test coverage typecheck types

validate: fmt-check lint test build ## Run formatting, typecheck, unit tests, and Worker build

deps: ## Install locked Node.js dependencies
	$(NPM) ci

fmt: ## Format TypeScript, JavaScript, CSS, JSON, and Markdown files
	$(PRETTIER) --write --no-error-on-unmatched-pattern $(FORMAT_PATHS)

fmt-check: ## Check formatting without changing files
	$(PRETTIER) --check --no-error-on-unmatched-pattern $(FORMAT_PATHS)

lint: typecheck ## Run TypeScript static analysis

typecheck: ## Check TypeScript types
	$(NPM) run typecheck

test: ## Run unit tests
	$(NPM) test

coverage: ## Run unit tests and generate coverage reports
	$(NPM) run coverage

types: ## Generate Cloudflare Worker types
	$(NPM) run types

dev: ## Start the local Wrangler development server
	$(NPM) run dev

build: typecheck ## Validate and bundle the Worker without deploying
	npx wrangler deploy --dry-run --config wrangler.jsonc

preview: build ## Preview the Worker locally
	npx wrangler dev --config wrangler.jsonc

deploy: ## Deploy the Worker to Cloudflare
	bash scripts/deploy.sh

migrate: ## Homebrew Worker does not define database migrations
	@echo 'No database migrations are defined for $(APP).'

clean: ## Remove generated build, Wrangler, and coverage files
	rm -rf dist .wrangler coverage tsconfig.tsbuildinfo
