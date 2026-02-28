module "iam_policy" {
  source      = "terraform-aws-modules/iam/aws//modules/iam-policy"
  version     = "6.4.0"
  name        = "test-iam-policy-persistent-ebs"
  description = "Allow EC2 instance to attach/detach the persistent EBS volume"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowEBSAttachDetach"
        Effect = "Allow"
        Action = [
          "ec2:AttachVolume",
          "ec2:DetachVolume",
          "ec2:DescribeVolumes",
          "ec2:DescribeVolumeStatus",
          "ec2:DescribeInstances",
        ]
        Resource = "*"
      }
    ]
  })
}