# Submission

Fork URL: <!-- paste the URL of your fork here -->

## Files to commit

- [ ] `terraform/` with your root module and `modules/network/`

## Questions

Answer in your own words. Where a question asks for output, paste it in a code block.

### Q1. Paste the plan for adding the `qa` environment. How many resources, which addresses? Then paste the plan for removing it again. Why is `for_each` over a map safer than `count` for this?

COunt refers to it's position in the index, so removing the first item shift the other resources, and if there arent as many resources as there are counts, then the final indexes just won't be implemented properly/destroyed. 

For_Each however refers to the key itself and removing the allocated item in the reosurce list impacts only it's related item. Not the other ones, order nonwithstanding. 

(The anaolgy I have built in my head. Count assigns people seats in a cinema. If the person in seat 1 leaves or doesnt show, then count will force everyone to shift down one seat. Prioritizing filling in the seats in order,, rather than having empty gaps. For_Each cares more for the person and the seat relation. Adams seat is seat 1, Bob's is seat 2 and Carlie is seat 3. If Bob doesn't show up, that's still Bob's seat, only Bob can and will sit there. As I finish typing this, I realize this metaphore is a bit odd, but a tleast it's memoriable)


**Your answer:**

 Plan after adding QA
-----------------------------------------------------------
 # module.network["qa"].aws_vpc.this will be created
  + resource "aws_vpc" "this" {
      + arn                                  = (known after apply)
      + cidr_block                           = "10.30.0.0/16"
      + default_network_acl_id               = (known after apply)
      + default_route_table_id               = (known after apply)
      + default_security_group_id            = (known after apply)
      + dhcp_options_id                      = (known after apply)
      + enable_dns_hostnames                 = true
      + enable_dns_support                   = true
      + enable_network_address_usage_metrics = (known after apply)
      + id                                   = (known after apply)
      + instance_tenancy                     = "default"
      + ipv6_association_id                  = (known after apply)
      + ipv6_cidr_block                      = (known after apply)
      + ipv6_cidr_block_network_border_group = (known after apply)
      + main_route_table_id                  = (known after apply)
      + network_firewall_association         = (known after apply)
      + owner_id                             = (known after apply)
      + region                               = "us-east-1"
      + tags                                 = {
          + "Environment" = "qa"
          + "Name"        = "qa"
        }
      + tags_all                             = {
          + "Environment" = "qa"
          + "Name"        = "qa"
          + "lab"         = "terraform-vpc-module"
          + "student"     = "amilius"
        }
    }

Plan: 10 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  ~ vpc_ids = {
      + qa      = (known after apply)
        # (2 unchanged attributes hidden)

Plan after removing QA
-----------------------------------------------------------
 # module.network["qa"].aws_vpc.this will be destroyed
  # (because module.network["qa"] is not in configuration)
  - resource "aws_vpc" "this" {
      - arn                                  = "arn:aws:ec2:us-east-1:686699774218:vpc/vpc-0a8875c273aa2f77b" -> null
      - assign_generated_ipv6_cidr_block     = false -> null
      - cidr_block                           = "10.30.0.0/16" -> null
      - default_network_acl_id               = "acl-030c193b2a1dfca3e" -> null
      - default_route_table_id               = "rtb-0c77d2e67aa85c535" -> null
      - default_security_group_id            = "sg-0a568082b9532f18a" -> null
      - dhcp_options_id                      = "dopt-0d5b6b21a0df85bf4" -> null
      - enable_dns_hostnames                 = true -> null
      - enable_dns_support                   = true -> null
      - enable_network_address_usage_metrics = false -> null
      - id                                   = "vpc-0a8875c273aa2f77b" -> null
      - instance_tenancy                     = "default" -> null
      - ipv6_netmask_length                  = 0 -> null
      - main_route_table_id                  = "rtb-0c77d2e67aa85c535" -> null
      - network_firewall_association         = [] -> null
      - owner_id                             = "686699774218" -> null
      - region                               = "us-east-1" -> null
      - tags                                 = {
          - "Environment" = "qa"
          - "Name"        = "qa"
        } -> null
      - tags_all                             = {
          - "Environment" = "qa"
          - "Name"        = "qa"
          - "lab"         = "terraform-vpc-module"
          - "student"     = "amilius"
        } -> null
        # (4 unchanged attributes hidden)
    }

Plan: 0 to add, 0 to change, 10 to destroy.

Changes to Outputs:
  ~ vpc_ids = {
      - qa      = "vpc-0a8875c273aa2f77b"
        # (2 unchanged attributes hidden)


### Q2. You first wrote `count` for the subnets and then removed the first availability zone. What did the plan want to do to the other subnets, and why? How does `for_each` avoid it?

**Your answer:**

I think I answered this earlier with my bad cinema seat anaolgy, so let me try again but more professionally....
When we removed the first availability zone, Terraform wanted to update the other count resources because their list positions shifted. It identified subnets by their index ([0], [1], etc.) rather than their availability zone. With for_each, each subnet is identified by its availability zone name, so Terraform only destroys the subnet belonging to the removed zone and leaves the others untouched.

### Q3. Paste the output of `./verify.sh`. It must end with **ALL CHECKS PASSED**.

**Your answer:**

PASS  terraform/modules/network has main.tf, variables.tf and outputs.tf
PASS  variable name has a type and a description
PASS  variable cidr has a type and a description
PASS  variable az_count has a type and a description
PASS  variable enable_nat has a type and a description
PASS  validation blocks on name, cidr and az_count (at least 3)
PASS  enable_nat defaults to false
PASS  subnets use for_each (not count) and cidrsubnet()
PASS  the NAT gateway is conditional (count = var.enable_nat ...)
PASS  outputs: vpc_id, public_subnet_ids and private_subnet_ids
== The root configuration ==
PASS  the module is called once, with for_each over var.environments
PASS  terraform fmt -check is clean
PASS  terraform validate passes
PASS  a CIDR outside /16-/20 is rejected by your validation (try /8)
PASS  no state file, .terraform/ or tfvars committed
PASS  no AWS keys in the repository
== The networks in AWS ==
Your handle (from your IAM user name): amilius
PASS  exactly two VPCs, for dev and staging (qa was added and removed again)
PASS  dev is 10.10.0.0/16 and staging is 10.20.0.0/16
PASS  dev: 2 public and 2 private subnets in 2 availability zones, all /24 inside the VPC
PASS  dev: the public subnets route to the internet gateway, the private ones do not
PASS  staging: 2 public and 2 private subnets in 2 availability zones, all /24 inside the VPC
PASS  staging: the public subnets route to the internet gateway, the private ones do not
PASS  no NAT Gateway exists (enable_nat is off)
== Terraform state ==
PASS  the state tracks both environments, and only those
PASS  terraform plan finds nothing to change

ALL CHECKS PASSED (25/25)

### Q4. **Tear down.** Paste the output of `./verify-teardown.sh`. It must end with **TEARDOWN VERIFIED**.

**Your answer:**

Checking account 686699774218, region us-east-1
Your handle: amilius
PASS  no VPC tagged lab=terraform-vpc-module and student=amilius
PASS  no NAT Gateway tagged lab=terraform-vpc-module and student=amilius (they bill every hour)
PASS  no Elastic IP tagged lab=terraform-vpc-module and student=amilius
PASS  no internet gateway tagged lab=terraform-vpc-module and student=amilius
PASS  no subnet tagged lab=terraform-vpc-module and student=amilius
PASS  no state file left in terraform/

TEARDOWN VERIFIED (6/6) in account 686699774218
