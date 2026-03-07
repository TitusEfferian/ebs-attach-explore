module "ecs_service" {
  source      = "terraform-aws-modules/ecs/aws//modules/service"
  version     = "7.3.1"
  name        = "busybox-persistent-ebs"
  cluster_arn = module.ecs.cluster_arn

  # EC2 launch type with bridge networking (simplest for host_path volumes)
  requires_compatibilities = ["EC2"]
  network_mode             = "bridge"
  cpu                      = 256
  memory                   = 256

  # Use the ASG capacity provider
  capacity_provider_strategy = {
    ec2-persistent-ebs = {
      capacity_provider = module.ecs.capacity_providers["ec2-persistent-ebs"].name
      weight            = 1
      base              = 1
    }
  }

  desired_count = 1

  # Host-path volume — maps to the EBS mount point on the EC2 host
  volume = {
    persistent-data = {
      name      = "persistent-data"
      host_path = "/mnt/ecs-data"
    }
  }

  container_definitions = {
    amazonlinux = {
      image     = "public.ecr.aws/amazonlinux/amazonlinux:2"
      command   = ["sh", "-c", "while true; do sleep 30; done"]
      cpu       = 256
      memory    = 256
      essential = true

      readonlyRootFilesystem = false

      # Required for ECS Exec — init process (PID 1) properly reaps
      # zombie processes from the SSM agent bind-mounted into the container
      linuxParameters = {
        initProcessEnabled = true
      }

      mountPoints = [
        {
          sourceVolume  = "persistent-data"
          containerPath = "/data"
          readOnly      = false
        }
      ]

      enable_cloudwatch_logging              = true
      create_cloudwatch_log_group            = true
      cloudwatch_log_group_name              = "/aws/ecs/aws-cli-persistent-ebs"
      cloudwatch_log_group_retention_in_days = 7
    }
  }

  # ECS Exec — shell into the container
  enable_execute_command = true

  # Single task on single instance — allow 0% min healthy for deployments
  deployment_minimum_healthy_percent = 0
  deployment_maximum_percent         = 100

  deployment_circuit_breaker = {
    enable   = true
    rollback = true
  }

  # IAM roles (auto-created by module)
  create_task_exec_iam_role = true
  task_exec_iam_role_name   = "busybox-task-exec-role"
  task_exec_iam_role_policies = {
    AmazonECSTaskExecutionRolePolicy = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
  }

  create_tasks_iam_role = true
  tasks_iam_role_name   = "busybox-task-role"
  tasks_iam_role_policies = {
    AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  }

  # Not using ECS-managed EBS, so no infrastructure role needed
  create_infrastructure_iam_role = false

  # Bridge mode — task uses host's SG, no per-task SG needed
  create_security_group = false

  tags = {
    Name = "busybox-persistent-ebs"
  }

  depends_on = [module.autoscaling]
}