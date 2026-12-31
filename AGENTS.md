# AGENTS.md — EduIntelligence Infrastructure

## Project overview

This repository contains AWS infrastructure as code for EduIntelligence AI.
Infrastructure repository: https://github.com/nthanniru/eduintelligence-infra
Application repository: https://github.com/nthanniru/eduintelligence-ai
Primary region: ap-south-1 (Mumbai), unless changed by the user.

The application repository owns Python, FastAPI, ML, MLflow integration,
Dockerfiles and application CI. This repository owns Terraform, Kubernetes
deployment configuration, infrastructure automation and documentation.

## Environments

- `stg`: staging
- `prod`: production

Use the same reusable Terraform modules for both environments.
Maintain separate environment configuration in `stg.tfvars` and `prod.tfvars`.
Do not duplicate modules or hardcode environment-specific values.
Production changes require explicit approval.

## Proposed repository structure

```text
.github/workflows/
terraform/
  bootstrap/
  environments/
    stg/backend.hcl
    stg/stg.tfvars
    prod/backend.hcl
    prod/prod.tfvars
  modules/
    networking/
    security-groups/
    iam/
    eks/
    ecr/
    rds/
    s3/
    kms/
    secrets-manager/
    alb/
    route53/
    cloudwatch/
  main.tf
  providers.tf
  versions.tf
  variables.tf
  outputs.tf
  locals.tf
kubernetes/
  base/
  overlays/stg/
  overlays/prod/
helm/
scripts/
docs/
.gitignore
README.md
AGENTS.md
```

This is a proposed structure, not a claim that all components exist.
Inspect the repository first and add modules incrementally.

## Terraform conventions

- Use reusable modules with clear main.tf, variables.tf and outputs.tf.
- Declare Terraform and provider version constraints in versions.tf.
- Commit .terraform.lock.hcl; never commit .terraform/, state files or plans.
- Use variables and locals instead of hardcoded configuration.
- Apply consistent tags: Project, Environment and ManagedBy.
- Use eduintelligence-${var.environment} as the standard resource prefix.
- Validate inputs and provide meaningful variable descriptions.
- Mark sensitive outputs as sensitive; do not expose secrets.
- Pin tested module and provider versions rather than floating versions.
- Document module purpose, inputs, outputs and dependencies.
- Keep bootstrap resources separate from dependent infrastructure.

## Terraform state

- Use an encrypted S3 backend with separate environment state keys:
  - eduintelligence/stg/terraform.tfstate
  - eduintelligence/prod/terraform.tfstate
- Use native S3 lockfiles where supported by the selected Terraform version.
- Never share state between environments.
- Never commit state, backups, credentials or saved plans.
- Do not create remote state resources without user approval.
- Document backend bootstrap and recovery.

## Security

- Never store AWS access keys, passwords, tokens or private keys in Git.
- Do not put real credentials in tfvars files.
- Use IAM least privilege; avoid wildcard permissions where practical.
- Use GitHub Actions OIDC with short-lived credentials instead of static keys.
- Use IRSA or EKS Pod Identity as appropriate.
- Keep RDS private and disable public access.
- Block S3 public access and enable encryption.
- Enable production deletion protection for stateful resources where appropriate.
- Use Secrets Manager for application secrets.
- Do not weaken security checks merely to make CI pass.

## Cost and deployment safety

- Initial AWS deployment target is stg; keep prod separate.
- Do not assume both environments should run simultaneously.
- Highlight recurring costs for EKS, RDS, NAT gateways, ALBs and logging.
- Prefer cost-conscious staging configurations without compromising security.
- Explain cost and security trade-offs.
- Do not create, modify or destroy AWS resources without explicit user approval.
- Never run terraform apply, terraform destroy or state mutation without approval.
- Do not commit or push without explicit approval.
- Show a plan and explain its impact before requesting deployment approval.

## Implementation roadmap

Implement incrementally, not all at once:

1. Repository structure and Terraform conventions.
2. Remote state bootstrap and environment configuration.
3. VPC, subnets, routing and networking.
4. IAM and security groups.
5. ECR repositories.
6. RDS PostgreSQL.
7. S3 MLflow artifact storage.
8. Secrets Manager.
9. EKS cluster and node groups.
10. MLflow deployment.
11. FastAPI deployment.
12. Ingress, DNS and TLS.
13. Prometheus, Grafana and CloudWatch integration.
14. Infrastructure CI/CD and production approvals.

Do not assume Kubernetes versions, instance sizes, CIDRs or domain names
without validating requirements and user decisions.

## CI/CD conventions

- Use GitHub Actions for formatting, validation, security checks and plans.
- Run terraform fmt -check -recursive and terraform validate where applicable.
- Add security scanning such as Checkov or Trivy when configured.
- Separate pull-request validation from deployment.
- Require explicit production approval before apply.
- Pin action versions or reviewed commit SHAs.
- Do not expose secrets or sensitive plan output in logs.

## Working with Codex

This is a hands-on learning project and a production-style implementation.

For every task:

1. Inspect existing repository files first.
2. Explain proposed changes and assumptions.
3. Make small, reviewable changes rather than the entire roadmap.
4. Preserve existing functionality and environment separation.
5. Run relevant formatting and validation checks.
6. Report changed files, commands, test results and unresolved issues.
7. Clearly identify checks not run or blocked.
8. Explain how to verify changes manually.
9. Ask for approval before commits, pushes or AWS deployment.

Do not invent resources, account IDs, credentials, domains or test results.
Ask the user before making consequential infrastructure decisions.
