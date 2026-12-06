# OpsCloud — Architecture

Target state của hệ thống. Build dần theo stage; sơ đồ này là đích đến.

```
                          Route 53 (hosted zone, health checks, routing policies)   [S8]
                                    |
                               Resolver / DNS Firewall                              [S8]
                                    |
                         CloudFront (OAC) -- ACM cert                               [S8]
                                    |
                        +-----------+-----------+
                        |   ALB (HTTP->HTTPS)   |                                    [S2]
                        +-----------+-----------+
                                    |
              +---------------------+---------------------+
              |          EC2 Auto Scaling Group           |                         [S2]
              |  (target tracking, warm pool, slow_start) |
              |  golden AMI <- EC2 Image Builder          |
              +---------------------+---------------------+
                   |                |                 |
          ElastiCache Redis   RDS/Aurora (proxy,   SQS/SNS/EventBridge              [S3/S4]
          (Multi-AZ)          read replica)        (priority queues, fanout, bus+archive)
                   |                |                 |
              +----+----------------+-----------------+----+
              |   S3 (Object Lock, versioning, CRR, lifecycle)  |                   [S3]
              +-------------------------------------------------+

  Networking (S1): VPC, public/private subnets multi-AZ, IGW, NAT GW, NACL, SG, VPC endpoints
  Cross-cutting ops:
    - Monitoring (S5): CW agent, metric filters, alarms+EC2 actions, Synthetics canary, dashboards
    - Fleet ops (S6): Session Manager, Run Command, Patch Manager, Inventory, State Manager/Distributor
    - Security (S7): IAM, Secrets Manager, KMS, SCP, Organizations, GuardDuty, Inspector, Security Hub, WAF, Config remediation
    - Cost/Perf (S9): cost allocation tags, Budgets, Compute Optimizer, Trusted Advisor
  Foundation (S0): CloudFormation nested stacks + StackSets, DeletionPolicy, drift detection
```

## Build order (dependency)

1. **A — Foundation:** S0 (CFN harness) -> S1 (VPC nền).
2. **B — Baseline application:** S2 (Compute) -> S3 (Data) -> S4 (Messaging).
3. **C — Operate baseline:** S5, S6, S7, S8 (thao tác lên tài nguyên pha B).
4. **D — Optimize:** S9 (cần mọi thứ đang chạy mới đo được).

> Quy tắc vàng: không bắt đầu pha C khi chưa xong tối thiểu baseline pha B
> (ít nhất VPC + 1 ASG sau ALB + 1 RDS).
