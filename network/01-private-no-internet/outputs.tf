output "region" {
  value = var.region
}

output "vpc_id" {
  value = aws_vpc.this.id
}

output "probe_instance_id" {
  value = aws_instance.probe.id
}
