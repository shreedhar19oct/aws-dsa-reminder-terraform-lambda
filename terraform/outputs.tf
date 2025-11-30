output "lambda_name" {
  value = aws_lambda_function.dsa_lambda.function_name
}

output "event_rule" {
  value = aws_cloudwatch_event_rule.daily_rule.name
}
