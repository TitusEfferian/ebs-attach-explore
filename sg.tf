module "security-group" {
  source             = "terraform-aws-modules/security-group/aws"
  version            = "5.3.1"
  vpc_id             = data.aws_vpc.default.id
  name               = "test-sg-persistent-ebs"
  egress_cidr_blocks = ["0.0.0.0/0"]
  egress_rules       = ["all-all"]
}