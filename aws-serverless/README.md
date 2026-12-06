# LambdaStore

> A production-grade serverless e-commerce backend built with AWS SAM — hands-on portfolio project for the AWS Developer Associate (DVA-C02) certification.

[![SAM](https://img.shields.io/badge/IaC-AWS%20SAM-orange)](https://aws.amazon.com/serverless/sam/)
[![Python](https://img.shields.io/badge/Runtime-Python%203.12-blue)](https://www.python.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-green)](LICENSE)

## Overview

LambdaStore is a serverless REST + WebSocket API for a fictional online store. Every feature maps directly to a DVA-C02 exam scenario — built incrementally across 50 stages so you learn by shipping real code.

| Domain | DVA-C02 Weight | Services |
|--------|---------------|----------|
| Development with AWS Services | 32% | Lambda, API Gateway, DynamoDB, S3, SQS, SNS, Kinesis |
| Security | 26% | Cognito, KMS, Secrets Manager, IAM roles |
| Deployment | 24% | CodePipeline, CodeBuild, CodeDeploy, SAM, ECS |
| Troubleshooting & Observability | 18% | X-Ray, CloudWatch, Lambda Powertools |

## Architecture

```mermaid
graph TB
    Client(["Client / Browser"])

    subgraph Auth["Authentication (S1)"]
        Cognito["Cognito User Pool\n+ Identity Pool"]
        KMS["KMS CMK\n(user data encryption)"]
        Secrets["Secrets Manager\n(DB credentials)"]
    end

    subgraph API["API Layer (S3)"]
        APIGW["API Gateway REST\n(throttle, cache, CORS)"]
        WS["API Gateway WebSocket\n(real-time updates)"]
    end

    subgraph Compute["Serverless Compute (S2)"]
        Products["Lambda: Products\n(DynamoDB CRUD)"]
        Cart["Lambda: Cart\n(ElastiCache session)"]
        Orders["Lambda: Orders\n(SQS FIFO → process)"]
        Upload["Lambda: Upload\n(S3 presigned URL)"]
        Search["Lambda: Search\n(DynamoDB GSI)"]
    end

    subgraph Data["Data Layer (S4)"]
        DDB["DynamoDB\n(GSI + TTL + Streams)"]
        S3Bucket["S3\n(product images)"]
        Redis["ElastiCache Redis\n(cart sessions)"]
    end

    subgraph Messaging["Event-Driven (S5)"]
        SQS["SQS FIFO\n(order queue)"]
        SNS["SNS\n(order notifications)"]
        EB["EventBridge\n(scheduled jobs)"]
        Kinesis["Kinesis\n(analytics stream)"]
        Streams["DynamoDB Streams\n(change events)"]
    end

    subgraph CICD["CI/CD Pipeline (S6)"]
        CP["CodePipeline"]
        CB["CodeBuild"]
        CD["CodeDeploy\n(Lambda canary)"]
    end

    subgraph Observability["Observability (S7)"]
        XRay["X-Ray\n(distributed tracing)"]
        CW["CloudWatch\n(metrics + alarms)"]
    end

    Client --> Cognito
    Client --> APIGW
    Client --> WS
    APIGW --> Products & Cart & Orders & Upload & Search
    Products --> DDB
    Cart --> Redis
    Orders --> SQS --> SNS
    Upload --> S3Bucket
    Search --> DDB
    DDB --> Streams --> Kinesis
    CP --> CB --> CD --> Compute
    Compute --> XRay
    Compute --> CW
```

## AWS Services Covered

`Cognito` `API Gateway` `Lambda` `DynamoDB` `ElastiCache` `S3`
`SQS` `SNS` `EventBridge` `Kinesis` `Step Functions`
`CodePipeline` `CodeBuild` `CodeDeploy` `CloudFormation` `SAM`
`X-Ray` `CloudWatch` `KMS` `Secrets Manager` `SSM Parameter Store`
`ECS Fargate` `ECR` `Elastic Beanstalk`

## Prerequisites

- AWS CLI v2 configured (`aws configure`)
- AWS SAM CLI (`pip install aws-sam-cli`)
- Python 3.12
- Docker (for `sam local invoke`)

## Quick Start

```bash
git clone https://github.com/your-username/lambdastore.git
cd lambdastore

# Deploy to dev (auto-creates S3 artifact bucket)
make deploy-dev

# Run unit tests
make test

# Tail Lambda logs
make logs-products

# Tear down all resources
make teardown
```

## Project Structure

```
lambdastore/
├── template.yaml               # SAM root — nested stacks
├── samconfig.toml              # Deployment config (dev/prod)
├── Makefile                    # Build automation
├── buildspec.yml               # CodeBuild CI spec
├── appspec.yaml                # CodeDeploy Lambda deployment spec
├── src/
│   ├── auth/                   # Cognito Lambda triggers       (Build 5)
│   ├── products/               # Product catalog CRUD           (Build 2)
│   ├── cart/                   # Cart + ElastiCache sessions    (Build 15)
│   ├── orders/                 # Orders + SQS FIFO              (Build 16)
│   ├── upload/                 # S3 presigned URL generator     (Build 10)
│   ├── search/                 # DynamoDB GSI full-text search  (Build 13)
│   ├── messaging/              # SQS/SNS/EventBridge handlers   (Build 17)
│   └── analytics/              # Kinesis + DynamoDB Streams     (Build 22)
├── infrastructure/
│   ├── auth.yaml               # Cognito + IAM + KMS            (Stage S1)
│   ├── api.yaml                # API Gateway REST + WebSocket   (Stage S3)
│   ├── data.yaml               # DynamoDB + S3 + ElastiCache    (Stage S4)
│   ├── messaging.yaml          # SQS + SNS + EventBridge        (Stage S5)
│   ├── pipeline.yaml           # CodePipeline + CodeDeploy      (Stage S6)
│   └── observability.yaml      # X-Ray + CloudWatch             (Stage S7)
└── tests/
    ├── unit/                   # pytest + moto mocks
    └── integration/            # Against deployed stack
```

## Build Stages

Built incrementally — each stage adds one DVA-C02 concept:

| Stage | Feature | DVA Domain |
|-------|---------|-----------|
| 1 | Lambda skeleton + SAM deploy | S2: Serverless basics |
| 2 | DynamoDB CRUD (products table) | S4: DynamoDB |
| 3 | S3 presigned URL (image upload) | S4: S3 |
| 4 | API Gateway REST endpoint | S3: API Gateway |
| 5 | Cognito User Pool auth | S1: Security |
| 6 | Cognito Identity Pool + S3 per-user prefix | S1: IAM |
| 7 | Lambda environment variables + SSM | S2: Config |
| 8 | DynamoDB conditional expressions | S4: DynamoDB advanced |
| 9 | DynamoDB GSI query (search) | S4: DynamoDB GSI |
| 10 | S3 CORS + multipart upload | S4: S3 advanced |
| 11 | API Gateway caching (TTL=300) | S3: Performance |
| 12 | API Gateway throttling + usage plan | S3: Throttling |
| 13 | ElastiCache Redis (cart sessions) | S4: ElastiCache |
| 14 | SQS FIFO queue (order processing) | S5: Messaging |
| 15 | SNS fan-out (order notifications) | S5: SNS |
| 16 | DynamoDB Streams → Lambda trigger | S5: Streams |
| 17 | Kinesis Data Stream (analytics) | S5: Kinesis |
| 18 | EventBridge scheduled rule (cleanup job) | S5: EventBridge |
| 19 | KMS CMK encryption (DynamoDB + S3) | S1: KMS |
| 20 | Secrets Manager (DB credentials rotation) | S1: Secrets |
| 21 | API Gateway Lambda authorizer (JWT) | S3: Auth |
| 22 | API Gateway WebSocket (real-time orders) | S3: WebSocket |
| 23 | X-Ray tracing (full distributed trace) | S7: Observability |
| 24 | CloudWatch custom metrics (Powertools EMF) | S7: Metrics |
| 25 | CloudWatch Alarms + SNS alerts | S7: Alarms |
| 26 | Lambda DLQ + error handling | S5: Reliability |
| 27 | Lambda Layers (shared utilities) | S2: Lambda advanced |
| 28 | Lambda aliases + versioning | S2: Versioning |
| 29 | Step Functions order workflow | S2: Orchestration |
| 30 | RDS Proxy connection pooling | S4: RDS |
| 31 | Lambda SnapStart (Java reference) | S2: Cold start |
| 32 | API Gateway canary deployment | S3: Canary |
| 33 | CodeCommit repository + branch policy | S6: CI/CD |
| 34 | CodeBuild project + buildspec | S6: Build |
| 35 | CodeDeploy Lambda canary (10% → 100%) | S6: Deploy |
| 36 | CodePipeline (Source→Build→Deploy) | S6: Pipeline |
| 37 | CloudFormation nested stacks + SAM | S6: IaC |
| 38 | CDK app (reference — TypeScript) | S6: CDK |
| 39 | Elastic Beanstalk worker tier | S6: Beanstalk |
| 40 | ECS Fargate task + ECR image | S6: Containers |
| 41 | CodeDeploy ECS blue/green | S6: Blue/Green |
| 42 | SAM CLI local testing + sam sync | S6: Local dev |
| 43 | X-Ray annotations + subsegments | S7: X-Ray advanced |
| 44 | CloudWatch Logs Insights queries | S7: Logs |
| 45 | Lambda cold start optimization | S7: Performance |
| 46 | DynamoDB DAX (read acceleration) | S7: DAX |
| 47 | API Gateway response caching invalidation | S7: Cache |
| 48 | CloudWatch Dashboard (full observability) | S7: Dashboard |
| 49 | WAF + API Gateway (rate limiting) | S1: WAF |
| 50 | Full integration test (end-to-end) | All domains |

See [Project Overview](../Notes/AWS-DVA-LambdaStore-Project-Overview.md) for detailed implementation notes.

## API Endpoints

| Method | Path | Auth | Description |
|--------|------|------|-------------|
| POST | `/auth/signup` | Public | Register new user |
| POST | `/auth/confirm` | Public | Confirm email |
| POST | `/auth/login` | Public | Authenticate → tokens |
| GET | `/products` | JWT | List products (paginated) |
| GET | `/products/{id}` | JWT | Get product detail |
| POST | `/products` | Admin | Create product |
| PUT | `/products/{id}` | Admin | Update product |
| DELETE | `/products/{id}` | Admin | Delete product |
| GET | `/cart` | JWT | Get user cart |
| POST | `/cart/items` | JWT | Add item to cart |
| DELETE | `/cart/items/{id}` | JWT | Remove cart item |
| POST | `/cart/checkout` | JWT | Checkout → SQS FIFO |
| GET | `/orders` | JWT | List user orders |
| GET | `/orders/{id}` | JWT | Get order status |
| POST | `/upload/presigned` | JWT | Get S3 presigned URL |
| GET | `/search?q=` | JWT | Search products (GSI) |

WebSocket: `wss://{api-id}.execute-api.ap-southeast-1.amazonaws.com/{stage}`
- `$connect` — Authenticate via Cognito token
- `$disconnect` — Clean up connection
- `order-update` — Receive real-time order status

## Cost Estimate

| Scenario | Estimated Cost |
|---------|---------------|
| Single lab session (deploy + test + teardown) | < $0.10 |
| Full 50-stage build (with teardown each session) | < $5.00 |
| Dev environment running 24/7 (low traffic) | < $2.00/month |

**Free tier covers:** Lambda, DynamoDB (25GB), API Gateway (1M calls), SQS, SNS, S3, CloudWatch, Cognito (50k MAU), X-Ray (100k traces), EventBridge, CodeBuild (100 min/month), CodePipeline (1 pipeline).

**Teardown after each session:** ElastiCache (~$0.017/hr), ECS Fargate, Secrets Manager ($0.40/secret), KMS CMK ($1/key).

See [Resources Tracker](../Resources%20Tracker/AWS-DVA-LambdaStore-Resources-Tracker.md) for cost tracking across sessions.

## License

MIT — see [LICENSE](LICENSE)
