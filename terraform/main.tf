terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  required_version = ">= 1.2.0"
}

provider "aws" {
  region = var.aws_region
}

# Make sure lambda.zip exists before applying
data "local_file" "lambda_zip" {
  filename = var.lambda_zip_path
}

# IAM Role for Lambda
resource "aws_iam_role" "lambda_role" {
  name = "${var.lambda_function_name}-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = { Service = "lambda.amazonaws.com" },
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Basic execution policy for logging
resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# SES send permission (least-possible actions)
resource "aws_iam_role_policy" "ses_send" {
  name = "${var.lambda_function_name}-ses-send"
  role = aws_iam_role.lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid = "AllowSESSend",
        Effect = "Allow",
        Action = [
          "ses:SendEmail",
          "ses:SendRawEmail"
        ],
        Resource = "*"  # tightened if you use a domain identity
      }
    ]
  })
}

# Lambda function
resource "aws_lambda_function" "dsa_lambda" {
  function_name = var.lambda_function_name
  filename      = var.lambda_zip_path
  role          = aws_iam_role.lambda_role.arn
  handler       = "index.handler"
  runtime       = "nodejs18.x"
  timeout       = 20

  source_code_hash = filebase64sha256(var.lambda_zip_path)

  environment {
    variables = {
      SENDER_EMAIL   = var.sender_email
      RECIPIENTS     = var.recipients_json
      SES_REGION     = var.ses_region
      BODY_TEXT      = var.body_text
    }
  }
}

# EventBridge scheduled rule
resource "aws_cloudwatch_event_rule" "daily_rule" {
  name                = "${var.lambda_function_name}-daily-rule"
  description         = "Daily DSA reminder schedule"
  schedule_expression = var.schedule_expression
}

resource "aws_cloudwatch_event_target" "target" {
  rule = aws_cloudwatch_event_rule.daily_rule.name
  arn  = aws_lambda_function.dsa_lambda.arn
  target_id = "dsa-lambda-target"
}

# Allow EventBridge to invoke Lambda
resource "aws_lambda_permission" "allow_eventbridge" {
  statement_id  = "AllowEventBridgeInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.dsa_lambda.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.daily_rule.arn
}
