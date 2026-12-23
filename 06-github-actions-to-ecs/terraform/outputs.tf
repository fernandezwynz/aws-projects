output "aws_region" {
  description = "Region used by this deployment."
  value       = var.aws_region
}

output "load_balancer_url" {
  description = "HTTP URL for the demo application."
  value       = "http://${aws_lb.main.dns_name}"
}

output "ecr_repository_name" {
  description = "ECR repository name used by the workflow."
  value       = aws_ecr_repository.app.name
}

output "ecs_cluster_name" {
  description = "ECS cluster name used by the workflow."
  value       = aws_ecs_cluster.main.name
}

output "ecs_service_name" {
  description = "ECS service name used by the workflow."
  value       = aws_ecs_service.app.name
}

output "ecs_task_family" {
  description = "ECS task-definition family used by the workflow."
  value       = aws_ecs_task_definition.app.family
}

output "github_actions_role_arn" {
  description = "IAM role ARN to add as the GitHub repository variable AWS_ROLE_ARN."
  value       = aws_iam_role.github_actions.arn
}
