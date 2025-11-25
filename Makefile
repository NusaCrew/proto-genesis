.PHONY: help install generate generate-go generate-node clean lint test

help: ## Display this help message
	@echo "Proto-Genesis - Protocol Buffer Code Generator"
	@echo ""
	@echo "Available targets:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'

install: ## Install all dependencies
	@echo "Installing dependencies..."
	@chmod +x scripts/*.sh
	@./scripts/install-deps.sh

generate: ## Generate code for both Go and Node.js
	@echo "Generating proto code..."
	@./scripts/generate.sh

generate-go: ## Generate code for Go only
	@echo "Generating Go code..."
	@./scripts/generate.sh --go-only

generate-node: ## Generate code for Node.js only
	@echo "Generating Node.js code..."
	@./scripts/generate.sh --node-only

clean: ## Clean generated files
	@echo "Cleaning generated files..."
	@rm -rf gen/go/*
	@rm -rf gen/node/*
	@rm -rf gen/openapi/*
	@echo "Clean complete!"

lint: ## Lint proto files using buf
	@echo "Linting proto files..."
	@buf lint

format: ## Format proto files using buf
	@echo "Formatting proto files..."
	@buf format -w

breaking: ## Check for breaking changes in proto files
	@echo "Checking for breaking changes..."
	@buf breaking --against '.git#branch=main'

deps-update: ## Update proto dependencies
	@echo "Updating proto dependencies..."
	@buf mod update

go-tidy: ## Tidy Go modules
	@echo "Tidying Go modules..."
	@go mod tidy

npm-install: ## Install npm packages
	@echo "Installing npm packages..."
	@npm install

test-server-go: generate-go ## Test Go server (requires implementation)
	@echo "Building Go server..."
	@cd examples && go run server.go

test-server-node: generate-node npm-install ## Test Node.js server
	@echo "Starting Node.js server..."
	@cd examples && node server.js

test-client-node: npm-install ## Test Node.js client
	@echo "Running Node.js client..."
	@cd examples && node client.js

all: install generate ## Install dependencies and generate all code

.DEFAULT_GOAL := help

