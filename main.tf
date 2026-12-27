resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.environment}-enterprise-vpc"
  }
}

locals {
  subnets = {
    public_a = {
      cidr   = "10.20.1.0/24"
      az     = "ap-southeast-1a"
      public = true
    }

    public_b = {
      cidr   = "10.20.2.0/24"
      az     = "ap-southeast-1b"
      public = true
    }

    private_a = {
      cidr   = "10.20.11.0/24"
      az     = "ap-southeast-1a"
      public = false
    }

    private_b = {
      cidr   = "10.20.12.0/24"
      az     = "ap-southeast-1b"
      public = false
    }
  }
}

resource "aws_subnet" "main" {
  for_each = local.subnets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.environment}-${replace(each.key, "_", "-")}"
    Tier = each.value.public ? "public" : "private"
  }
}