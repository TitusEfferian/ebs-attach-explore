module "ecs" {
  source       = "terraform-aws-modules/ecs/aws"
  version      = "7.3.1"
  cluster_name = "test-ecs-cluster-persistent-ebs"
  capacity_providers = {
    ec2-persistent-ebs = {
      auto_scaling_group_provider = {
        auto_scaling_group_arn         = module.autoscaling.autoscaling_group_arn
        managed_draining               = "ENABLED"
        managed_termination_protection = "ENABLED"

        managed_scaling = {
          maximum_scaling_step_size = 1
          minimum_scaling_step_size = 1
          status                    = "ENABLED"
          target_capacity           = 100
        }
      }
    }
  }
}