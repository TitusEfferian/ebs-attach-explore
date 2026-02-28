data "aws_caller_identity" "current" {

}

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "public_single_az" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
  filter {
    name   = "availability-zone"
    values = ["ap-northeast-1a"]
  }
}


data "aws_ssm_parameter" "ecs_optimized_ami" {
  name = "/aws/service/ecs/optimized-ami/amazon-linux-2023/recommended/image_id"
}