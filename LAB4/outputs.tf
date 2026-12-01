output "autoscaling_group_name" {
  description = "Nom de l'Auto Scaling Group."
  value       = aws_autoscaling_group.ec2.name
}

output "launch_template_id" {
  description = "Identifiant du Launch Template utilisé par l'ASG."
  value       = aws_launch_template.ec2.id
}

output "asg_min_size" {
  description = "Nombre minimum configuré d'instances."
  value       = aws_autoscaling_group.ec2.min_size
}

output "asg_max_size" {
  description = "Nombre maximum configuré d'instances."
  value       = aws_autoscaling_group.ec2.max_size
}

output "asg_arn" {
  description = "ARN de l'Auto Scaling Group."
  value       = aws_autoscaling_group.ec2.arn
}
