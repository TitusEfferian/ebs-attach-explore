# resource "aws_ebs_volume" "persistent" {
#   availability_zone = "ap-northeast-1a"
#   size              = 10
#   iops              = 3000
#   throughput        = 125
#   type              = "gp3"
# }