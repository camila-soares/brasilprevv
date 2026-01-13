variable "aws_region" {
  type        = string
  description = "AWS region to deploy resources into."
}

variable "environment" {
  type        = string
  description = "Environment name (e.g. dev, staging, prod)."
}

variable "project_name" {
  type        = string
  description = "Project identifier for naming/tagging."
}

variable "domain_root" {
  type        = string
  description = "Root domain, e.g. 10appfootball.com.br"
  default     = "10appfootball.com.br"
}

variable "api_subdomain" {
  type        = string
  description = "API subdomain label (without the root), e.g. api"
  default     = "api"
}

variable "route53_zone_id" {
  type        = string
  description = "Route53 hosted zone ID for the root domain."
}

variable "cognito_domain_prefix" {
  type        = string
  description = "Cognito hosted UI domain prefix (must be globally unique within region)."
}

variable "google_client_id" {
  type        = string
  description = "Google OAuth client ID."
  sensitive   = true
}

variable "google_client_secret" {
  type        = string
  description = "Google OAuth client secret."
  sensitive   = true
}

variable "callback_urls" {
  type        = list(string)
  description = "OAuth callback URLs."
  default = [
    "https://10appfootball.com.br/auth/callback",
    "http://localhost:3000/auth/callback",
  ]
}

variable "logout_urls" {
  type        = list(string)
  description = "OAuth logout URLs."
  default = [
    "https://10appfootball.com.br/",
    "http://localhost:3000/",
  ]
}

variable "vpc_id" {
  type        = string
  description = "VPC ID where RDS (and optionally Lambda) will run."
}

variable "db_subnet_ids" {
  type        = list(string)
  description = "Subnet IDs (recommended private subnets) for the RDS subnet group."
}

variable "db_instance_class" {
  type        = string
  description = "RDS instance class."
  default     = "db.t4g.micro"
}

variable "db_engine_version" {
  type        = string
  description = "Postgres engine version."
  default     = "15.5"
}

variable "db_allocated_storage" {
  type        = number
  description = "RDS allocated storage (GB)."
  default     = 20
}

variable "db_publicly_accessible" {
  type        = bool
  description = "Whether the DB is publicly accessible (recommended false)."
  default     = false
}

variable "db_deletion_protection" {
  type        = bool
  description = "Whether deletion protection is enabled on the DB."
  default     = true
}

variable "db_skip_final_snapshot" {
  type        = bool
  description = "If true, skip final snapshot on destroy (not recommended for prod)."
  default     = true
}

variable "db_final_snapshot_identifier" {
  type        = string
  description = "Final snapshot identifier to use when db_skip_final_snapshot=false."
  default     = null
}

variable "db_allowed_cidr_blocks" {
  type        = list(string)
  description = "Optional list of CIDR blocks allowed to connect to Postgres (5432)."
  default     = []
}

variable "db_allowed_security_group_ids" {
  type        = list(string)
  description = "Optional list of security group IDs allowed to connect to Postgres (5432)."
  default     = []
}

variable "db_username" {
  type        = string
  description = "Master username for Postgres."
  default     = "postgres"
}

variable "db_password" {
  type        = string
  description = "Master password for Postgres."
  sensitive   = true
}

variable "db_name" {
  type        = string
  description = "Initial database name."
  default     = "tenappfootball"
}

variable "lambda_vpc_enabled" {
  type        = bool
  description = "If true, deploy Lambda inside VPC (needed to reach private RDS). Requires subnets with NAT for Stripe outbound."
  default     = true
}

variable "lambda_subnet_ids" {
  type        = list(string)
  description = "Subnet IDs for Lambda VPC config (must have NAT if Stripe outbound is required)."
  default     = []
}

variable "tags" {
  type        = map(string)
  description = "Extra tags to apply to resources."
  default     = {}
}

