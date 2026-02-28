output "vpc" {
  value = data.aws_vpc.default.id
}

output "image_id" {
  value     = data.aws_ssm_parameter.ecs_optimized_ami.value
  sensitive = true
}