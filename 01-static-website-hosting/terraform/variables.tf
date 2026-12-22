variable "aws_region" {
  description = "AWS region for the S3 bucket and CloudFront-scoped WAF. Use us-east-1."
  type        = string
  default     = "us-east-1"
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name."
  type        = string
}

variable "domain_name" {
  description = "Optional domain name covered by the ACM certificate."
  type        = string
  default     = ""
}

variable "hosted_zone_id" {
  description = "Optional Route 53 hosted zone ID for domain_name."
  type        = string
  default     = ""
}

variable "acm_certificate_arn" {
  description = "Optional ACM certificate ARN in us-east-1 covering domain_name."
  type        = string
  default     = ""
}
