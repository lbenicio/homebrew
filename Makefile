NPM ?= npm

.DEFAULT_GOAL := help

.PHONY: help deps dev typecheck test coverage types build deploy version

help: ## Show available targets
	@awk 'BEGIN {FS = ":.*##"} /^[a-zA-Z0-9_-]+:.*##/ {printf "\033[36m%-18s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

deps: ## Install locked Node.js dependencies
	$(NPM) ci

dev: ## Start the local Wrangler development server
	$(NPM) run dev

typecheck: ## Run the TypeScript type checker
	$(NPM) run typecheck

test: ## Run unit tests
	$(NPM) test

coverage: ## Run tests and generate coverage reports
	$(NPM) run coverage

types: ## Generate Cloudflare Worker types
	$(NPM) run types

build: typecheck ## Validate and bundle the Worker without deploying
	npx wrangler deploy --dry-run --config wrangler.jsonc

deploy: ## Deploy the Worker to Cloudflare
	$(NPM) run deploy

version: ## Print the project version
	@$(NPM) pkg get version | tr -d '"'
