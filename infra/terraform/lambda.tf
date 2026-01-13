data "archive_file" "lambda_zip" {
  type        = "zip"
  source_dir  = "${path.module}/lambda"
  output_path = "${path.module}/lambda.zip"
}

resource "aws_security_group" "lambda" {
  count       = var.lambda_vpc_enabled ? 1 : 0
  name        = "${local.name_prefix}-lambda-sg"
  description = "Security group for API Lambda"
  vpc_id      = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = local.common_tags
}

resource "aws_lambda_function" "api" {
  function_name = "${local.name_prefix}-api"
  role          = aws_iam_role.lambda.arn

  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  handler = "handler.handler"
  runtime = "nodejs20.x"

  timeout     = 30
  memory_size = 512

  dynamic "vpc_config" {
    for_each = var.lambda_vpc_enabled ? [1] : []
    content {
      subnet_ids         = var.lambda_subnet_ids
      security_group_ids = [aws_security_group.lambda[0].id]
    }
  }

  environment {
    variables = {
      ENVIRONMENT = var.environment
      PROJECT     = var.project_name

      # Configure via console/CI after apply (do not hardcode secrets in repo):
      STRIPE_SECRET_KEY       = ""
      STRIPE_WEBHOOK_SECRET   = ""
      STRIPE_PRICE_AMADOR_ID  = ""
      STRIPE_PRICE_PRO_ID     = ""
      STRIPE_PRICE_PREMIUM_ID = ""
      APP_WEB_URL             = "https://10appfootball.com.br"
    }
  }

  tags = local.common_tags
}

