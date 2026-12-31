# VPC networking module

The reusable module in `terraform/modules/networking` creates one VPC with DNS
resolution and hostnames enabled, an internet gateway, and public, private
application, and isolated private database subnets. Each subnet tier has one
subnet per configured availability zone. Public subnets route to the internet
gateway. Application subnets route to NAT gateways only when NAT is enabled.
Database route tables contain only the VPC-local route, so database subnets have
no direct internet route.

## NAT gateway cost and availability

Each NAT gateway has an hourly charge and data processing charges. Its Elastic IP
also has applicable costs. Staging places its single NAT gateway in the first
configured AZ. Application traffic originating in the second AZ crosses AZs to
reach that NAT gateway, which can add cross-AZ data transfer charges. The shared
gateway also creates a single-AZ dependency for all staging application egress.
Production places one NAT gateway in each AZ, avoiding cross-AZ NAT routing and
improving AZ-level egress availability at the cost of another gateway and its
processing charges. Disabling NAT avoids these NAT costs, but private application
subnets cannot initiate general internet egress.

Database subnets remain isolated regardless of the NAT setting. If database
patching or package downloads require egress, use an explicitly reviewed private
access design rather than adding a default internet route to database subnets.

## Inputs and outputs

All subnet CIDR lists must contain one entry per configured AZ and use the same
ordering. The module requires at least two unique AZs. NAT count must be zero
when disabled, or between one and the configured AZ count when enabled. The
module exposes the VPC ID, subnet IDs, route table IDs, and NAT gateway IDs.

Staging uses `10.20.0.0/16` and production uses `10.30.0.0/16`. Each currently
has two `/24` public subnets, two `/20` private application subnets, and two
`/24` private database subnets. Terraform checks that all subnet ranges are
inside the VPC, do not overlap, and use AWS-supported IPv4 subnet prefix sizes
from `/16` through `/28`. Check for conflicts with existing and planned connected
networks before deployment; Terraform cannot detect external network overlap.
