output "load_balancer_url" {
  value = "http://${aws_lb.main.dns_name}"
}

output "product_ecr_repository" {
  value = aws_ecr_repository.product.repository_url
}

output "cart_ecr_repository" {
  value = aws_ecr_repository.cart.repository_url
}

output "cloud_map_namespace" {
  value = aws_service_discovery_private_dns_namespace.main.name
}
