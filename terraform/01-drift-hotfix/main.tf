locals {
  name = "lab-tf-01"
}

resource "random_id" "suffix" {
  byte_length = 4
}

# ---------------------------------------------------------------- Rete

resource "aws_vpc" "this" {
  cidr_block = "10.20.0.0/16"
  tags       = { Name = local.name }
}

resource "aws_security_group" "app" {
  name        = "${local.name}-app"
  description = "Application tier"
  vpc_id      = aws_vpc.this.id

  ingress {
    description = "HTTPS from anywhere"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${local.name}-app" }
}

# ---------------------------------------------------------------- Storage

resource "aws_s3_bucket" "artifacts" {
  bucket        = "${local.name}-artifacts-${random_id.suffix.hex}"
  force_destroy = true # solo per il lab: permette destroy anche con oggetti dentro
}

resource "aws_s3_bucket_versioning" "artifacts" {
  bucket = aws_s3_bucket.artifacts.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "artifacts" {
  bucket = aws_s3_bucket.artifacts.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ---------------------------------------------------------------- Output

output "region" {
  value = var.region
}

output "security_group_id" {
  value = aws_security_group.app.id
}

output "bucket_name" {
  value = aws_s3_bucket.artifacts.bucket
}
