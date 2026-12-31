# EduIntelligence infrastructure

This repository owns infrastructure code and deployment configuration for
EduIntelligence AI. Application code, FastAPI, ML/MLflow integration, Dockerfiles,
and application CI belong in the separate application repository.

## Networking architecture

Terraform configuration lives in `terraform/`. The root configuration defines
shared provider settings, input validation, standard names, and tags. Reusable
modules will be added under `terraform/modules/` as infrastructure requirements
are confirmed. The `stg` and `prod` directories keep their variable files and
future backend settings separate while sharing the same root configuration and
modules.

The networking module defines a VPC, public subnets, private application
subnets, isolated private database subnets, an internet gateway, and optional
NAT gateways. Database subnets have no default internet route. The AWS provider
uses the standard AWS credential chain when future AWS operations are run. Do
not add credentials to this repository. The primary region is `ap-south-1`
unless project requirements change.

## Repository layout

```text
AGENTS.md
README.md
.gitignore
.github/workflows/terraform-ci.yml
terraform/
  environments/
    stg/stg.tfvars
    stg/backend.hcl
    prod/prod.tfvars
    prod/backend.hcl
  modules/networking/
    main.tf
    variables.tf
    outputs.tf
    versions.tf
  main.tf
  providers.tf
  versions.tf
  variables.tf
  locals.tf
  outputs.tf
kubernetes/
helm/
scripts/
docs/
```

See [docs/networking.md](docs/networking.md) for subnet behavior and NAT gateway
cost and availability trade-offs.

## Local validation

Install Terraform 1.10.x, then run the following from the repository root:

```shell
terraform fmt -check -recursive terraform
terraform -chdir=terraform init -backend=false
terraform -chdir=terraform validate
terraform -chdir=terraform test
terraform -chdir=terraform/modules/networking test
```

The GitHub Actions workflow runs formatting, validation, and mock-provider tests
on pull requests and on pushes to `develop` or `main` when Terraform files
change. It initializes without a backend and does not apply or access AWS
resources.

## Environment and state workflow

Use the same root configuration and modules for both environments, selecting the
matching variable file:

```shell
terraform -chdir=terraform plan -var-file=environments/stg/stg.tfvars
terraform -chdir=terraform plan -var-file=environments/prod/prod.tfvars
```

Remote state is intentionally not configured yet. After an encrypted S3 backend
is approved and bootstrapped, configure separate state keys in the corresponding
`backend.hcl` files: `eduintelligence/stg/terraform.tfstate` and
`eduintelligence/prod/terraform.tfstate`. Keep bootstrap resources separate from
the infrastructure that depends on them. Review a plan and obtain explicit
approval before any deployment; production changes need explicit approval.

## Cost and security considerations

No AWS resources are created until Terraform is applied. NAT gateways, EKS,
RDS, ALBs, and logging can incur recurring charges. Evaluate staging cost and
security trade-offs before deployment. Use short-lived credentials,
least-privilege access, encrypted private state, and private networking for
stateful services.
