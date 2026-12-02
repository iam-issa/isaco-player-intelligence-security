# ISACO Baseball Operations — Player Intelligence Platform Security

**Project 01 | AWS Cloud Security & Identity Engineering**

A hands-on AWS security project that simulates access control, data protection, auditing, and Infrastructure as Code for a fictional professional baseball organization.

> **Important:** All data used in this project is synthetic and fictional. No real player, team, credential, or proprietary baseball information is included.

---

## Project Overview

ISACO Baseball Operations operates a fictional Player Intelligence Platform used by multiple baseball departments:

- Professional Scouting
- Amateur Scouting
- International Scouting
- Player Development
- Baseball Research & Analytics
- Baseball Systems

The objective of Project 01 was to design and validate a security model where each department receives only the AWS access required for its business responsibilities.

The project focuses on:

- Least-privilege IAM
- AWS STS temporary credentials
- S3 prefix-level authorization
- Separation of duties
- Global bucket security controls
- CloudTrail audit evidence
- IAM Access Analyzer
- Terraform / Infrastructure as Code
- Positive and negative authorization testing

---

## Architecture

The final architecture below summarizes the validated identity flow, least-privilege roles, S3 data layer, security controls, and Terraform management model.

![ISACO Project 01 Security Architecture](docs/architecture/isaco-project01-architecture.png)


---

## Core AWS Services

| Service | Purpose |
|---|---|
| AWS IAM | Department roles, trust policies, and least-privilege permissions |
| AWS STS | Temporary assumed-role sessions |
| Amazon S3 | Synthetic Player Intelligence data storage |
| AWS CloudTrail | Object-level audit evidence |
| IAM Access Analyzer | External access review |
| Terraform | Infrastructure-as-Code representation and drift detection |

---

## Security Design Principles

### 1. Temporary Access

Human test identities do not receive direct operational permissions to Player Intelligence data.

Instead:

```text
IAM test user
        ↓
sts:AssumeRole
        ↓
Temporary STS credentials
        ↓
Department role
        ↓
Authorized S3 prefixes
```

This reduces reliance on long-lived operational permissions.

---

### 2. Least Privilege

Each department receives only the actions and resources required for its role.

Example:

```text
Professional Scouting

pro-scouting/*
├── GetObject    ALLOW
├── PutObject    ALLOW
└── DeleteObject DENY

baseball-analytics/reports/pro-scouting/*
└── GetObject    ALLOW

baseball-analytics/models/*
└── DENY
```

---

### 3. Separation of Duties

Departments cannot automatically access all Player Intelligence data.

For example, Baseball Analytics can consume selected operational inputs but cannot read the Amateur Scouting draft board or Systems application configuration.

Professional Scouting can consume approved analytics reports but cannot access proprietary analytics models.

---

### 4. Destructive Actions Are Restricted

`s3:DeleteObject` was intentionally not granted to the validated department roles.

Negative authorization tests confirmed that deletion attempts returned:

```text
AccessDenied
```

---

## Validated IAM Roles

### ISACO-ProfessionalScoutingRole

**Trusted principal**

```text
isaco-scouting-test
```

**Owned namespace**

```text
pro-scouting/*
```

**Allowed**

- `s3:ListBucket` on approved prefixes
- `s3:GetObject`
- `s3:PutObject`
- Read approved Professional Scouting analytics reports

**Not granted**

- `s3:DeleteObject`
- Amateur Scouting data
- Player Development data
- Proprietary Baseball Analytics models
- Systems data

#### Validation Results

| Test | Expected | Observed |
|---|---:|---:|
| Read own scouting evaluation | ALLOW | PASS |
| Read Amateur Draft Board | DENY | PASS |
| Read approved analytics report | ALLOW | PASS |
| Read proprietary analytics model | DENY | PASS |
| Write in own namespace | ALLOW | PASS |
| Delete in own namespace | DENY | PASS |

---

### ISACO-BaseballAnalyticsRole

**Trusted principal**

```text
isaco-analytics-test
```

**Owned namespace**

```text
baseball-analytics/*
```

**Allowed**

- Read/write Analytics-owned data
- Read Professional Scouting evaluations
- Read Amateur Scouting evaluations
- Read International Scouting prospect reports
- Read Player Development plans and progress reports
- Read Systems schemas

**Explicit business exclusions**

```text
amateur-scouting/draft-board/*
systems/application-config/*
```

#### Validation Results

| Test | Expected | Observed |
|---|---:|---:|
| Read Pro Scouting evaluation | ALLOW | PASS |
| Read Player Development plan | ALLOW | PASS |
| Read Amateur Draft Board | DENY | PASS |
| Read Systems schema | ALLOW | PASS |
| Read Systems application config | DENY | PASS |
| Read Analytics model | ALLOW | PASS |
| Write Analytics research data | ALLOW | PASS |
| Delete Analytics object | DENY | PASS |

---

### ISACO-PlayerDevelopmentRole

**Trusted principal**

```text
isaco-player-development-test
```

**Owned namespace**

```text
player-development/*
```

**Allowed**

- `s3:GetObject`
- `s3:PutObject`
- Read approved Player Development analytics reports

**Not granted**

- `s3:DeleteObject`
- Professional Scouting data
- Proprietary Baseball Analytics models
- Unrelated departmental resources

#### Validation Results

| Test | Expected | Observed |
|---|---:|---:|
| Read own development plan | ALLOW | PASS |
| Write progress report | ALLOW | PASS |
| Read Pro Scouting evaluation | DENY | PASS |
| Read proprietary Analytics model | DENY | PASS |
| Read approved Player Development analytics report | ALLOW | PASS |
| Delete own object | DENY | PASS |

---

## Global S3 Security Controls

### Block Public Access

All bucket-level Block Public Access controls were enabled.

This prevents accidental public exposure through ACLs or bucket policies.

---

### HTTPS-Only Access

A global S3 bucket policy enforces secure transport.

Conceptually:

```json
{
  "Effect": "Deny",
  "Action": "s3:*",
  "Condition": {
    "Bool": {
      "aws:SecureTransport": "false"
    }
  }
}
```

Validation:

```text
HTTPS GetObject
→ ALLOW

HTTP GetObject
→ DENY
→ explicit deny in a resource-based policy
```

This demonstrates an important AWS authorization principle:

> **An explicit Deny overrides an Allow.**

---

## CloudTrail Audit Validation

A dedicated trail was created:

```text
ISACO-Project01-S3DataEvents
```

It captured S3 data events for the Player Intelligence bucket.

Validated event types:

- `GetObject`
- `PutObject`
- `DeleteObject`

Controlled activity using `ISACO-PlayerDevelopmentRole` produced:

```text
GetObject
→ Success

PutObject
→ Success

DeleteObject
→ AccessDenied
```

CloudTrail identified the caller as an STS assumed-role session:

```text
assumed-role/ISACO-PlayerDevelopmentRole/...
```

This demonstrated that both authorized and denied object-level activity could be audited.

After evidence collection, CloudTrail logging was stopped to avoid unnecessary ongoing S3 data-event costs.

---

## IAM Access Analyzer

Analyzer:

```text
ISACO-Project01-ExternalAccess
```

Type:

```text
Resource analysis — External access
```

Zone of trust:

```text
Current AWS account
```

Final verified result:

```text
Findings (0)
No findings to show
```

Within the analyzer's supported-resource scope, no unexpected external access path was identified.

---

## Infrastructure as Code — Terraform

After validating the architecture manually, existing AWS resources were imported into Terraform.

Terraform-managed components include:

- S3 Player Intelligence bucket
- S3 Public Access Block
- HTTPS-only S3 bucket policy
- Professional Scouting IAM role and inline policy
- Baseball Analytics IAM role and inline policy
- Player Development IAM role and inline policy
- IAM Access Analyzer

---

### Terraform Import Strategy

The goal was **not** to recreate validated infrastructure.

Instead:

```text
Existing AWS infrastructure
        ↓
Terraform configuration
        ↓
terraform import
        ↓
terraform plan
        ↓
Drift detection
        ↓
Controlled reconciliation
        ↓
Zero drift
```

---

### Real Drift Detected

Terraform identified subtle metadata inconsistencies that were difficult to see manually.

#### Professional Scouting

Two IAM tag keys contained trailing spaces.

Terraform detected the inconsistency and the tags were normalized.

#### Player Development

The tag:

```text
Enviroment
```

was corrected to:

```text
Environment
```

Terraform was applied only after confirming that the changes affected metadata and not authorization logic.

Final result:

```text
No changes. Your infrastructure matches the configuration.
```

---

## Cross-Role Authorization Example

One of the strongest demonstrations in the project used the same object:

```text
baseball-analytics/models/acquisition-model-v1.json
```

Different roles produced different outcomes:

| Role | Result |
|---|---|
| ISACO-ProfessionalScoutingRole | DENY |
| ISACO-BaseballAnalyticsRole | ALLOW |

This demonstrates authorization based on business responsibility rather than broad bucket-level access.

---

## Final Security Validation

The final validation matrix included:

- IAM positive authorization tests
- IAM negative authorization tests
- Cross-department access restrictions
- DeleteObject restrictions
- HTTPS-only enforcement
- CloudTrail audit validation
- External access review
- Terraform drift reconciliation

**Final result:**

```text
29 validation controls/tests
29 PASS
```

---

## Troubleshooting Highlights

Several real troubleshooting scenarios occurred during implementation:

### AWS CLI Availability

PowerShell initially did not recognize the AWS CLI.

AWS CLI v2 was installed and the terminal restarted before STS testing continued.

### InvalidClientTokenId

An Analytics source profile initially failed because its IAM test identity did not yet have valid CLI credentials.

The profile configuration was corrected before role-assumption testing continued.

### Misleading S3 Denial

A negative test initially targeted an object that had not yet been uploaded.

After creating the intended object, the test was repeated and produced the expected `s3:GetObject AccessDenied`.

### Terraform Drift

Terraform exposed subtle inconsistencies in IAM resource metadata, demonstrating how IaC can identify configuration drift beyond obvious infrastructure changes.

---

## Security Outcomes

Project 01 demonstrated:

- IAM least-privilege design
- Identity-based vs resource-based authorization
- Trust policy vs permissions policy separation
- STS temporary credentials
- Prefix-level S3 authorization
- Positive and negative access testing
- Explicit Deny behavior
- Secure transport enforcement
- S3 data-event auditing
- External-access analysis
- Infrastructure import
- Terraform drift detection
- Declarative infrastructure reconciliation

---

## Repository Structure

```text
ISACO-Project01-GitHub/
│
├── .gitignore
├── README.md
│
├── terraform/
│   ├── .terraform.lock.hcl
│   ├── versions.tf
│   ├── provider.tf
│   ├── s3.tf
│   ├── s3-bucket-policy.tf
│   ├── iam-professional-scouting.tf
│   ├── iam-baseball-analytics.tf
│   ├── iam-player-development.tf
│   └── access-analyzer.tf
│
├── docs/
│   ├── ISACO Project 01 — Final Security Validation Record.docx
│   └── architecture/
│       └── isaco-project01-architecture.png
│
├── evidence/
│   ├── iam/
│   ├── s3/
│   ├── cloudtrail/
│   ├── access-analyzer/
│   └── terraform/
│
└── sample-data/
    ├── amateur-scouting/
    ├── baseball-analytics/
    ├── player-development/
    ├── pro-scouting/
    ├── systems/
    └── README
```

---

## Evidence Handling

Only sanitized evidence should be committed to the repository.

Never publish:

- AWS Secret Access Keys
- Session tokens
- Temporary credentials
- Raw credential files
- Sensitive account information not required to explain the project

---

## Project Status

**Core security implementation: COMPLETE**

Completed:

- IAM / STS authorization model
- Professional Scouting validation
- Baseball Analytics validation
- Player Development validation
- S3 global security controls
- CloudTrail audit evidence
- IAM Access Analyzer validation
- Terraform import and drift reconciliation
- Final architecture diagram
- Final Security Validation Record
- Sanitized evidence organization
- Public GitHub portfolio repository

Remaining:

- Final cost review
- AWS resource teardown
- Interview / Project Defense
- Résumé bullets
- LinkedIn project presentation

---

### Skills Demonstrated

- AWS Identity and Access Management (IAM)
- AWS Security Token Service (STS)
- Amazon S3 Security
- AWS CloudTrail
- IAM Access Analyzer
- Terraform
- Infrastructure as Code
- Least Privilege
- Role-Based Access Control
- Cloud Security
- Security Logging & Auditing
- Authorization Troubleshooting

---

## Copyright

© 2026 Isaac Santana. All rights reserved.

This repository is published for portfolio, educational review, and professional evaluation purposes only. No permission is granted to copy, redistribute, reproduce, or create derivative works from this project without explicit written authorization from the author.
