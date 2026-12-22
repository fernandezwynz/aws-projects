variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-west-2"
}

variable "db_username" {
  description = "Master username for the demo database."
  type        = string
  default     = "appadmin"
}

variable "db_password" {
  description = "Master password. Supply from a secret manager or environment; never commit it."
  type        = string
  sensitive   = true
}
