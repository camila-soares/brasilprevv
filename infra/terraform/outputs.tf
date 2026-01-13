output "api_invoke_url" {
  description = "Default invoke URL (execute-api) for the HTTP API."
  value       = aws_apigatewayv2_api.http.api_endpoint
}

output "api_custom_domain" {
  description = "Custom domain FQDN for the API."
  value       = local.api_fqdn
}

output "cognito_user_pool_id" {
  description = "Cognito User Pool ID."
  value       = aws_cognito_user_pool.this.id
}

output "cognito_web_client_id" {
  description = "Cognito App Client ID (web)."
  value       = aws_cognito_user_pool_client.web.id
}

output "cognito_issuer" {
  description = "JWT issuer URL for token validation."
  value       = "https://cognito-idp.${var.aws_region}.amazonaws.com/${aws_cognito_user_pool.this.id}"
}

output "cognito_hosted_ui_domain" {
  description = "Cognito hosted UI domain (base)."
  value       = "https://${aws_cognito_user_pool_domain.this.domain}.auth.${var.aws_region}.amazoncognito.com"
}

output "rds_endpoint" {
  description = "RDS Postgres endpoint (hostname:port)."
  value       = aws_db_instance.postgres.endpoint
}

