#
#   name        string. Validation: only lowercase letters, digits and "-", 2 to 20 characters.
#   cidr        string. Validation: a valid CIDR with a prefix length between /16 and /20.
#   az_count    number, default 2. Validation: 1 to 3.
#   enable_nat  bool, default false.
#
# Validation example:
#   validation {
#     condition     = can(cidrhost(var.cidr, 0))
#     error_message = "cidr must be a valid CIDR block."
#   }


variable "name" {
  description = "Name of the environment"
  type        = string

  validation {
    condition     = length(var.name) >= 2 && length(var.name) <= 20 && can(regex("^[a-z0-9-]+$", var.name))
    error_message = "Name must be 2-20 characters, lowercase letters, digits or hyphens."
  }
}

variable "cidr" {
  description = "CIDR block for the VPC"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.cidr)) && tonumber(split("/", var.cidr)[1]) >= 16 && tonumber(split("/", var.cidr)[1]) <= 20
    error_message = "CIDR must be valid and have a prefix between /16 and /20."
  }
}

variable "az_count" {
  description = "Number of availability zones"
  type        = number
  default     = 2

  validation {
    condition     = var.az_count >= 1 && var.az_count <= 3
    error_message = "Availability zone count must be between 1 and 3."
  }
}

variable "enable_nat" {
  description = "Whether to create NAT infrastructure"
  type        = bool
  default     = false
}
