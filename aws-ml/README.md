# aws-ml

Component of the Cloud Commerce Platform, built by the **MLA-C01** track.

- **Role:** a demand-forecast or product-recommendation model trained on the order data of `aws-data/` (SageMaker).
- **Input:** the curated order data of `aws-data/`, or the program samples until it exists.
- **IaC:** CloudFormation. Stacks are named `ccp-aws-ml-<part>` and tagged `Cert=MLA`, `Owner=learner`.
- **Component plan:** written at the next MLA-C01 session.
