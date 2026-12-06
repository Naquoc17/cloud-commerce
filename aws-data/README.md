# aws-data

Component of the Cloud Commerce Platform, built by the **DEA-C01** track.

- **Role:** order analytics on AWS: `order.v1` events to S3, Glue catalog and jobs, Athena queries.
- **Input:** `samples/orders.jsonl` until real orders exist.
- **IaC:** CloudFormation. Stacks are named `ccp-aws-data-<part>` and tagged `Cert=DEA`, `Owner=learner`.
- **Component plan:** written at the next DEA-C01 session.
