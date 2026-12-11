# Example (done for you): the zones, the VPC and its internet gateway. They use the inputs
# var.cidr, var.name and var.az_count, so write variables.tf first.
data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  azs  = slice(data.aws_availability_zones.available.names, 0, var.az_count) # the first az_count zones
  tags = { Environment = var.name }
}

resource "aws_vpc" "this" {
  cidr_block           = var.cidr
  enable_dns_hostnames = true
  tags                 = merge(local.tags, { Name = var.name })
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id
  tags   = merge(local.tags, { Name = "${var.name}-igw" })
}

#   Use aws_vpc.this.id, aws_internet_gateway.this.id and local.azs, like the example above.
#   - public subnets: one per zone, for_each over the zone names (NOT count), /24s from cidrsubnet()
#   - private subnets: one per zone, for_each, other /24s
#   - one public route table (0.0.0.0/0 -> internet gateway) with associations
#   - ONLY when var.enable_nat is true: an Elastic IP, a NAT Gateway in the first public subnet, a private
#     route table (0.0.0.0/0 -> NAT) and its associations. Use count = var.enable_nat ? 1 : 0.
#     (A NAT Gateway costs money every hour: the default is off.)
#   - tag everything Name = "${var.name}-..." and Environment = var.name

# Public subnets: 
resource "aws_subnet" "public" {
  for_each = toset(local.azs)

  vpc_id                  = aws_vpc.this.id
  availability_zone       = each.key
  cidr_block              = cidrsubnet(var.cidr, 8, index(local.azs, each.key))
  map_public_ip_on_launch = true

  tags = merge(local.tags, {
    Name = "${var.name}-public-${each.key}"
  })
}

# Private subnets: 
resource "aws_subnet" "private" {
  for_each = toset(local.azs)

  vpc_id            = aws_vpc.this.id
  availability_zone = each.key
  cidr_block = cidrsubnet(
    var.cidr,
    8,
    index(local.azs, each.key) + var.az_count
  )

  tags = merge(local.tags, {
    Name = "${var.name}-private-${each.key}"
  })
}

# Public routing
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  tags = merge(local.tags, {
    Name = "${var.name}-public-rt"
  })
}

resource "aws_route" "public" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this.id
}

resource "aws_route_table_association" "public" {
  for_each = toset(local.azs)

  subnet_id      = aws_subnet.public[each.key].id
  route_table_id = aws_route_table.public.id
}

# Optional NAT infrastructure
resource "aws_eip" "nat" {
  count  = var.enable_nat ? 1 : 0
  domain = "vpc"

  tags = merge(local.tags, {
    Name = "${var.name}-nat-eip"
  })
}

resource "aws_nat_gateway" "this" {
  count = var.enable_nat ? 1 : 0

  allocation_id = aws_eip.nat[0].id
  subnet_id     = aws_subnet.public[local.azs[0]].id

  tags = merge(local.tags, {
    Name = "${var.name}-nat"
  })

  depends_on = [aws_internet_gateway.this]
}

resource "aws_route_table" "private" {
  count  = var.enable_nat ? 1 : 0
  vpc_id = aws_vpc.this.id

  tags = merge(local.tags, {
    Name = "${var.name}-private-rt"
  })
}

resource "aws_route" "private" {
  count = var.enable_nat ? 1 : 0

  route_table_id         = aws_route_table.private[0].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.this[0].id
}

resource "aws_route_table_association" "private" {
  for_each = var.enable_nat ? toset(local.azs) : toset([])

  subnet_id      = aws_subnet.private[each.key].id
  route_table_id = aws_route_table.private[0].id
}
