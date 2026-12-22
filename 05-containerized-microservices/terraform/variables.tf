variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-west-2"
}

variable "product_image" {
  description = "Container image URI for the product service."
  type        = string
  default     = "public.ecr.aws/docker/library/nginx:alpine"
}

variable "cart_image" {
  description = "Container image URI for the cart service."
  type        = string
  default     = "public.ecr.aws/docker/library/nginx:alpine"
}
