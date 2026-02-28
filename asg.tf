module "autoscaling" {
  source              = "terraform-aws-modules/autoscaling/aws"
  version             = "4.9.0"
  name                = "test-asg-persistent-ebs"
  min_size            = 1
  max_size            = 1
  desired_capacity    = 1
  health_check_type   = "EC2"
  vpc_zone_identifier = data.aws_subnets.public_single_az.id
}