terraform {
  required_version = ">= 1.10"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    external = {
      source  = "hashicorp/external"
      version = "~> 2.3"
    }
  }
}

# Provided: your handle (your IAM user name, shortened). Everyone in this class shares one AWS account,
# so every resource is tagged with it and the checks only look at yours.
data "external" "me" {
  program = ["bash", "${path.module}/../.lab/handle.sh", "--json"]
}

provider "aws" {
  region = "us-east-1"
  default_tags {
    tags = {
      lab     = "terraform-vpc-module"
      student = data.external.me.result.student
    }
  }
}

# One network per environment. Adding an environment must be ONE line here.
variable "environments" {
  description = "Environment name to VPC CIDR"
  type        = map(string)
  default = {
    dev     = "10.10.0.0/16"
    staging = "10.20.0.0/16"
  }
}

# connecting to the network module, which is in a subdirectory. The module has its own variables.tf and outputs.tf.
module "network" {
  for_each = var.environments # for each enviornment variable we set earlier above, we will build a network. 
  source   = "./modules/network"
  name     = each.key
  cidr     = each.value
  # enable_nat is left at its default (false)
}

output "vpc_ids" {
  description = "The IDs of the VPCs in each environment"
  value       = { for environment, network in module.network : environment => network.vpc_id }
}





# TODO (Part 2): call the module once per environment with for_each over var.environments.
#   source = "./modules/network", name = each.key, cidr = each.value
#   Leave enable_nat at its default.
