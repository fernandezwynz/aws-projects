variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-west-2"
}

variable "project_name" {
  description = "Prefix used to name AWS resources."
  type        = string
  default     = "gha-ecs-demo"
}

variable "github_repository_owner" {
  description = "GitHub account or organization that owns the repository."
  type        = string
  default     = "fernandezwynz"
}

variable "github_repository_name" {
  description = "GitHub repository name containing this project."
  type        = string
  default     = "aws-projects"
}

variable "github_branch" {
  description = "Only this branch is permitted to assume the deployment role."
  type        = string
  default     = "main"
}

variable "desired_count" {
  description = "Number of Fargate tasks to keep running."
  type        = number
  default     = 1
}
