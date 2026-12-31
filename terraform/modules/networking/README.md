# Networking module

Creates the shared VPC network foundation for one environment: VPC, internet
gateway, public subnets, private application subnets, isolated database
subnets, route tables, associations, and optional NAT gateways. It uses only
the AWS provider and explicit Terraform resources.

## Inputs

See `variables.tf` for descriptions and validation. Subnet CIDR lists must each
have one IPv4 CIDR per configured availability zone, in the same AZ order. At
least two unique AZs are required. A VPC precondition checks that subnet ranges
are contained in the VPC, do not overlap, and use AWS-supported `/16` through
`/28` prefixes. NAT must be disabled with a count of zero or enabled with a
count from one through the AZ count. Public IP auto-assignment defaults to false.

## Outputs

Exports the VPC ID, public/application/database subnet IDs, public and private
route table IDs, and NAT gateway IDs. Subnet and route table lists follow the
configured availability zone order.

## Dependencies

Requires the HashiCorp AWS provider configured by the calling root module. No
external VPC module or AWS credentials are embedded in this module.
