# OpsCloud AWS

Project CloudOps end-to-end để học và luyện chứng chỉ **AWS SOA-C02 (SysOps Administrator Associate)**
theo cách *vừa học vừa build*. Mỗi câu hỏi trong dump là một tình huống vận hành thực tế,
được hiện thực hóa thành một phần của hệ thống bằng **CloudFormation (IaC-first)**.

> Tài liệu thiết kế (curriculum, question bank, blueprint) nằm trong Obsidian vault.
> Repo này chứa phần **code IaC** thực tế.

---

## Kiến trúc target

Web application production (web tier + data tier + messaging) bọc bởi một lớp operations
đầy đủ: monitoring, auto-remediation, patch/fleet management, security guardrails, DNS/CDN,
và cost/performance governance. Sơ đồ chi tiết: [docs/architecture.md](docs/architecture.md).

---

## Cấu trúc repo

```
opscloud-aws/
├── README.md
├── templates/            # CloudFormation templates, một folder mỗi stage
│   ├── 00-foundation/    # S0 — CFN nền: nested stacks, StackSets, naming/tagging
│   ├── 01-network/       # S1 — VPC, subnets, NAT, NACL, SG, VPC endpoints, flow logs
│   ├── 02-compute/       # S2 — Launch Template, ASG, ALB/NLB, Image Builder
│   ├── 03-data/          # S3 — RDS/Aurora, ElastiCache, S3 (Object Lock, CRR)
│   ├── 04-messaging/     # S4 — SQS, SNS, EventBridge, Lambda
│   ├── 05-monitoring/    # S5 — CW agent, alarms, Synthetics canary, dashboards
│   ├── 06-ssm/           # S6 — Session Manager, Patch Manager, State Manager
│   ├── 07-security/      # S7 — IAM, KMS, Secrets, Config remediation, Security Hub
│   ├── 08-dns-cdn/       # S8 — Route 53, CloudFront, ACM, Transit Gateway
│   └── 09-cost/          # S9 — Budgets, billing alarms, quota alarms
├── params/               # <env>-<stack>.json parameter files
├── runbooks/             # SSM Automation documents + remediation docs
├── scripts/              # deploy/teardown helpers (aws cloudformation CLI)
├── docs/
│   ├── question-mapping.md   # link mỗi Q# -> template/resource
│   └── architecture.md
└── .gitignore
```

---

## Naming & convention

- **Resource prefix:** `opscloud-<stage>-<resource>` (vd `opscloud-net-vpc`, `opscloud-cmp-asg`).
- **Stack naming:** `opscloud-s<n>-<component>` (vd `opscloud-s1-network`).
- **Tags bắt buộc:** `Project=OpsCloud`, `Stage=S<n>`, `CostCenter-Project=<value>`, `Environment=lab`.
- **Region chính:** `us-east-1` (cross-region demo: `us-west-2` / `eu-west-1`).
- YAML 2-space indent; mỗi template có `Description` + `Parameters` + `Outputs`. No emoji.

---

## Deploy / teardown

```powershell
# Deploy một stack
.\scripts\deploy.ps1 -Stack opscloud-s1-network -Template templates/01-network/vpc.yaml -Params params/lab-network.json

# Teardown (xóa stack để tránh phí)
.\scripts\teardown.ps1 -Stack opscloud-s1-network
```

> **Cost discipline:** Free Tier — build -> test -> teardown trong cùng session.
> Resource tốn tiền dù idle: NAT Gateway, ALB/NLB, RDS/Aurora, ElastiCache, Transit Gateway.

---

## Tiến độ build

Theo Build Track 4 pha (Foundation → Baseline app → Operate → Optimize). Trạng thái từng
stage cập nhật trong [docs/question-mapping.md](docs/question-mapping.md).

| Pha | Stages | Trạng thái |
|-----|--------|-----------|
| A — Foundation | S0, S1 | Chưa bắt đầu |
| B — Baseline application | S2, S3, S4 | Locked |
| C — Operate baseline | S5, S6, S7, S8 | Locked |
| D — Optimize | S9 | Locked |
