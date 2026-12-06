.PHONY: build deploy-dev deploy-staging deploy-prod test test-unit test-integration \
        lint validate teardown teardown-staging logs-products logs-orders logs-cart \
        invoke-local-products sync watch

STACK_NAME  ?= lambdastore
STAGE       ?= dev
REGION      ?= ap-southeast-1
PROFILE     ?= default

# ─────────────────────────────────────────────────────────────────────────────
# Build & Deploy
# DVA S6: sam build = CodeBuild equivalent (local)
# DVA S6: sam deploy = CloudFormation changeset + execute
# ─────────────────────────────────────────────────────────────────────────────
build:
	sam build --parallel --cached

deploy-dev: build
	sam deploy --config-env dev

deploy-staging: build
	sam deploy --config-env staging

deploy-prod: build
	sam deploy --config-env prod

# DVA S6: sam sync — hot-reload during development (no CloudFormation changeset)
sync:
	sam sync --stack-name $(STACK_NAME)-$(STAGE) --watch --resource-id ProductsFunction

# ─────────────────────────────────────────────────────────────────────────────
# Testing
# DVA S6: CodeBuild runs these same commands in buildspec.yml
# ─────────────────────────────────────────────────────────────────────────────
test-unit:
	python -m pytest tests/unit -v --tb=short -x

test-integration:
	python -m pytest tests/integration -v --tb=short \
		-x --stack-name=$(STACK_NAME)-$(STAGE) --region=$(REGION)

test: test-unit

# ─────────────────────────────────────────────────────────────────────────────
# Lint & Validate
# DVA S6: sam validate --lint runs cfn-lint on template.yaml
# ─────────────────────────────────────────────────────────────────────────────
validate:
	sam validate --lint

lint: validate
	python -m ruff check src/ tests/

# ─────────────────────────────────────────────────────────────────────────────
# Local Invoke — no AWS deployment needed
# DVA S6: sam local invoke for Lambda testing
# ─────────────────────────────────────────────────────────────────────────────
invoke-local-products:
	sam local invoke ProductsFunction \
		-e events/list-products.json \
		--env-vars events/env.json

invoke-local-orders:
	sam local invoke OrdersFunction \
		-e events/create-order.json \
		--env-vars events/env.json

# ─────────────────────────────────────────────────────────────────────────────
# Logs — tail CloudWatch Logs
# DVA S7: sam logs wraps CloudWatch Logs Insights
# ─────────────────────────────────────────────────────────────────────────────
logs-products:
	sam logs --name ProductsFunction \
		--stack-name $(STACK_NAME)-$(STAGE) --tail --region $(REGION)

logs-orders:
	sam logs --name OrdersFunction \
		--stack-name $(STACK_NAME)-$(STAGE) --tail --region $(REGION)

logs-cart:
	sam logs --name CartFunction \
		--stack-name $(STACK_NAME)-$(STAGE) --tail --region $(REGION)

# ─────────────────────────────────────────────────────────────────────────────
# Teardown — IMPORTANT: run after every lab session for paid resources
# DVA Cost: ElastiCache, ECS Fargate, Secrets Manager, KMS CMK have hourly costs
# ─────────────────────────────────────────────────────────────────────────────
teardown:
	@echo "Deleting stack: $(STACK_NAME)-$(STAGE) in $(REGION)"
	@echo "This will delete: Lambda, DynamoDB (DATA LOSS), S3 (DATA LOSS), API Gateway"
	@read -p "Confirm? [y/N] " confirm && [ "$$confirm" = "y" ] || exit 1
	aws cloudformation delete-stack \
		--stack-name $(STACK_NAME)-$(STAGE) \
		--region $(REGION) \
		--profile $(PROFILE)
	@echo "Stack deletion initiated. Monitor in CloudFormation console."

teardown-staging:
	aws cloudformation delete-stack \
		--stack-name $(STACK_NAME)-staging \
		--region $(REGION) \
		--profile $(PROFILE)

# ─────────────────────────────────────────────────────────────────────────────
# Outputs — show deployed resource URLs
# ─────────────────────────────────────────────────────────────────────────────
outputs:
	aws cloudformation describe-stacks \
		--stack-name $(STACK_NAME)-$(STAGE) \
		--region $(REGION) \
		--query 'Stacks[0].Outputs' \
		--output table
