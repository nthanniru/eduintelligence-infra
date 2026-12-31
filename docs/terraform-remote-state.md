# Terraform remote state

## Architecture

Staging and production initially use the same AWS account and one dedicated S3
bucket in `ap-south-1`. Their state objects are separate:

- Staging: `eduintelligence/stg/terraform.tfstate`
- Production: `eduintelligence/prod/terraform.tfstate`

The S3 backend uses native lock files, so each state key has an independent
`.tflock` object. It does not use DynamoDB or Terraform workspaces. The bucket
has AES256 server-side encryption, versioning, all S3 public access blocks, and
a bucket policy denying requests that do not use HTTPS. Critical bucket
configuration has Terraform `prevent_destroy` lifecycle protection. Versioning
provides prior state versions for recovery; it is not a substitute for access
controls or a tested recovery procedure.

All three configuration files use the same bucket-name template:
`eduintelligence-terraform-state-<AWS_ACCOUNT_ID>`. After confirming the
intended AWS account, replace `<AWS_ACCOUNT_ID>` consistently in
`terraform/bootstrap/terraform.tfvars`,
`terraform/environments/stg/backend.hcl`, and
`terraform/environments/prod/backend.hcl` with that account's ID and verify the
resulting name is globally unique before any real bootstrap plan or backend
initialization. Do not add credentials or other secrets to those files. The
layout can later move to separate AWS accounts, with separate roles and bucket
access policies.

## Bootstrap workflow

The independent `terraform/bootstrap` root has no backend block and starts with
local state because its purpose is to create the remote-state bucket. The
bucket does not exist before bootstrap. Before a real plan, verify the intended
AWS identity, replace the placeholder bucket name, inspect the complete plan,
and obtain explicit approval before applying it. No AWS identity lookup or
resource operation is part of current validation.

After the bucket is created, retain and protect the bootstrap local state file.
If the team later chooses to move bootstrap state into S3, first add a distinct
bootstrap state key and backend configuration as a separately reviewed change.
Use Terraform's state migration workflow only after checking the source state,
destination key, bucket access, and backup. Verify the migrated state and the
bootstrap resources before archiving the local copy. Never delete or discard the
only verified bootstrap state during migration; the bucket must not be
recreated or orphaned because its state was lost.

## Root backend initialization

Run these commands from the repository root only after the bucket is approved
and created and its placeholder has been replaced. The `TF_DATA_DIR` values are
absolute paths based on the repository-root `$PWD`, so they remain correct when
Terraform changes into `terraform/` through `-chdir`. Keep one data directory per
environment; each stores its own backend metadata and provider data.

Before initializing, verify the AWS identity and confirm which environment the
command targets:

```bash
aws sts get-caller-identity
```

```bash
TF_DATA_DIR="$PWD/terraform/.terraform-stg" terraform -chdir=terraform init \
  -backend-config=environments/stg/backend.hcl
```

```bash
TF_DATA_DIR="$PWD/terraform/.terraform-prod" terraform -chdir=terraform init \
  -backend-config=environments/prod/backend.hcl
```

These use separate local Terraform data directories and explicit backend files;
they do not use `-reconfigure` or request state migration. Do not point one
environment's data directory at the other environment. If a data directory is
already associated with a different backend, stop and inspect it; do not
reconfigure it or accept a state-copy prompt. Use an unused, environment-specific
directory only after confirming the backend file and key.

Before any future plan or apply, repeat identity verification and explicitly
confirm both the `TF_DATA_DIR` and the environment variable file. For example,
from the repository root:

```bash
aws sts get-caller-identity
TF_DATA_DIR="$PWD/terraform/.terraform-stg" terraform -chdir=terraform plan \
  -var-file=environments/stg/stg.tfvars
```

```bash
aws sts get-caller-identity
TF_DATA_DIR="$PWD/terraform/.terraform-prod" terraform -chdir=terraform plan \
  -var-file=environments/prod/prod.tfvars
```

Review the selected state key and plan before any apply. Never treat a previous
environment's initialized data directory as the active environment. The backend
files and these real-backend commands are intentionally not used by CI
validation.

## Security

- Never commit credentials, Terraform state, saved plans, or local bootstrap
  state.
- Restrict bucket access with IAM. S3 state can contain sensitive infrastructure
  metadata even when Terraform marks outputs sensitive.
- Separate state keys and native lock files prevent state sharing, but do not by
  themselves provide IAM isolation between staging and production.
- Versioning supports recovery from overwritten or deleted state objects.
- `prevent_destroy` is Terraform configuration protection, not absolute AWS
  deletion protection. Authorized users can change configuration or delete
  resources outside Terraform.
- Native S3 lock files replace DynamoDB locking for this implementation.
- Stronger production isolation should use separate IAM roles and preferably a
  separate AWS account.
- GitHub Actions OIDC authentication is a separate future change. Current
  validation and mock-provider tests need no AWS credentials.

## Future IAM permissions

Grant only the required bucket and object permissions to each environment role:

- `s3:ListBucket` on the bucket, constrained by the environment state-key
  prefix and the corresponding lock-file prefix.
- `s3:GetObject` and `s3:PutObject` on that environment's state object.
- `s3:GetObject`, `s3:PutObject`, and `s3:DeleteObject` on that environment's
  `.tflock` object for native lock acquisition and release.
- `s3:GetObjectVersion` on the state object and `s3:ListBucketVersions` on the
  bucket only for operators authorized to find and recover previous versions.

Do not provision IAM users, roles, or policies as part of this bootstrap module.
The exact policy should be reviewed against the selected Terraform backend
operations and recovery process before use.

## Rollback and recovery

Use S3 object version history to identify and recover a known-good state version
through an approved recovery procedure. Do not edit state JSON by hand. For a
lock file, first verify no Terraform process still owns it and identify the
lock ID and operation. Use `terraform force-unlock` only after confirming the
lock is stale; an active lock must not be removed. Preserve the local bootstrap
state until any later migration is verified and backed up.
