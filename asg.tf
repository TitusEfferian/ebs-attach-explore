module "autoscaling" {
  source              = "terraform-aws-modules/autoscaling/aws"
  version             = "9.2.0"
  name                = "test-asg-persistent-ebs"
  min_size            = 1
  max_size            = 1
  desired_capacity    = 1
  health_check_type   = "EC2"
  vpc_zone_identifier = data.aws_subnets.public_single_az.ids
  instance_type       = "t3.medium"
  security_groups = [
    module.security-group.security_group_id
  ]
  block_device_mappings = [
    {
      device_name = "/dev/xvdf"
      ebs = {
        volume_size           = 10
        volume_type           = "gp3"
        iops                  = 3000
        throughput            = 125
        delete_on_termination = false # Set to false if you want volumes to stick around after the instance dies
      }
    }
  ]
  # lt
  launch_template_name        = "example-asg"
  launch_template_description = "Launch template example"
  ebs_optimized               = true
  enable_monitoring           = true
  image_id                    = data.aws_ssm_parameter.ecs_optimized_ami.value

  # iam
  create_iam_instance_profile = true
  iam_role_name               = "ecs-ec2-instance-role-persistent-ebs"
  iam_role_description        = "EC2 instance role for ECS with persistent EBS"
  iam_role_policies = {
    AmazonEC2ContainerServiceforEC2Role = "arn:aws:iam::aws:policy/service-role/AmazonEC2ContainerServiceforEC2Role"
    AmazonSSMManagedInstanceCore        = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
    EBSAttachPolicy                     = module.iam_policy.arn
  }
  user_data = base64encode(templatefile("${path.module}/user_data.sh.tftpl", {
    ecs_cluster_name    = "test-ecs-cluster-persistent-ebs"
    # ebs_volume_id       = aws_ebs_volume.persistent.id
    ebs_host_mount_path = "/mnt/ecs-data"
    region              = "ap-northeast-1"
  }))


  # Required for ECS managed termination protection
  autoscaling_group_tags = {
    AmazonECSManaged = true
  }
  protect_from_scale_in = true

  metadata_options = {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2 # Required for ECS containers
  }
}