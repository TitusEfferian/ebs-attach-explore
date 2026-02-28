aws ec2 describe-instances \ 
--filters "Name=tag:aws:autoscaling:groupName,Values=test-asg-persistent-ebs" "Name=instance-state-name,Values=running" \ 
--query 'Reservations[].Instances[].[InstanceId,PublicIpAddress,SubnetId]' \ 
--output table --region ap-northeast-1

aws ecs describe-tasks \ 
--cluster test-ecs-cluster-persistent-ebs \ 
--tasks 45253cd199a940a79659abae0ca981da \
	--query 'tasks[].containers[].{name:name,lastStatus:lastStatus,managedAgents:managedAgents}' \
	--region ap-northeast-1
