output "api_url" {
  value = "${aws_api_gateway_stage.api.invoke_url}/items"
}

output "cognito_user_pool_id" {
  value = aws_cognito_user_pool.users.id
}

output "cognito_app_client_id" {
  value = aws_cognito_user_pool_client.api.id
}
