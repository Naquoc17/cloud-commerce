# cloud-commerce

Monorepo of the **Cloud Commerce Platform** program.

- Plan (Obsidian vault): `Programming/Projects/Cloud Commerce Platform/CCP-Program-Plan.md`
- The data contract (`schema/`) is written at integration milestone I-00.

## AWS components

| Folder | Track | Role |
|---|---|---|
| `aws-network/` | SAA-C03 | VPC, ALB, CloudFront, Route 53, WAF |
| `aws-serverless/` | DVA-C02 | LambdaStore: serverless backend (SAM), imported with history |
| `aws-ops/` | SOA-C02 | OpsCloud: monitoring, alarms, backup, patching, imported with history |
| `aws-data/` | DEA-C01 | order analytics: S3, Glue, Athena |
| `aws-ml/` | MLA-C01 | model on the order data (SageMaker) |

All AWS components use CloudFormation / SAM; every stack is tagged `Owner=learner`.
