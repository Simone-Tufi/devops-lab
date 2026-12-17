locals {
  name = "lab-net-01"

  # edge: subnet pubblica (ingresso/uscita verso internet)
  # app:  subnet privata (workload)
  subnets = {
    edge = { cidr = cidrsubnet(var.vpc_cidr, 8, 0), public = true }
    app  = { cidr = cidrsubnet(var.vpc_cidr, 8, 1), public = false }
  }
}

# Non tutte le AZ supportano ogni tipo di istanza (es. use1-az3 in us-east-1):
# usa solo AZ dove il tipo scelto è disponibile.
locals {
  instance_type = "t3.micro"
}

data "aws_ec2_instance_type_offerings" "probe" {
  location_type = "availability-zone"

  filter {
    name   = "instance-type"
    values = [local.instance_type]
  }
}

locals {
  az = sort(data.aws_ec2_instance_type_offerings.probe.locations)[0]
}

# ---------------------------------------------------------------- VPC

resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = local.name }
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id
  tags   = { Name = local.name }
}

resource "aws_subnet" "this" {
  for_each = local.subnets

  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value.cidr
  availability_zone       = local.az
  map_public_ip_on_launch = each.value.public

  tags = {
    Name = "${local.name}-${each.key}"
    Tier = each.value.public ? "public" : "private"
  }
}

# ---------------------------------------------------------------- NAT

resource "aws_eip" "nat" {
  domain = "vpc"
  tags   = { Name = "${local.name}-nat" }
}

resource "aws_nat_gateway" "this" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.this["app"].id

  tags = { Name = local.name }

  depends_on = [aws_internet_gateway.this]
}

# ---------------------------------------------------------------- Routing

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }

  tags = { Name = "${local.name}-public" }
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.this.id
  }

  tags = { Name = "${local.name}-private" }
}

resource "aws_route_table_association" "this" {
  for_each = local.subnets

  subnet_id      = aws_subnet.this[each.key].id
  route_table_id = each.value.public ? aws_route_table.public.id : aws_route_table.private.id
}

# ---------------------------------------------------------------- Workload

resource "aws_security_group" "probe" {
  name        = "${local.name}-probe"
  description = "Probe instance: no inbound, all outbound"
  vpc_id      = aws_vpc.this.id

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${local.name}-probe" }
}

data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_instance" "probe" {
  ami                    = nonsensitive(data.aws_ssm_parameter.al2023.value)
  instance_type          = local.instance_type
  subnet_id              = aws_subnet.this["app"].id
  vpc_security_group_ids = [aws_security_group.probe.id]
  user_data              = file("${path.module}/probe.sh")

  metadata_options {
    http_tokens = "required"
  }

  tags = { Name = "${local.name}-probe" }
}
