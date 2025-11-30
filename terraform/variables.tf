variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

variable "lambda_function_name" {
  type    = string
  default = "dsa-reminder-lambda"
}

variable "lambda_zip_path" {
  type    = string
  default = "../lambda.zip"
}

variable "schedule_expression" {
  type    = string
  default = "cron(30 1 * * ? *)" # daily 07:00 IST approx — adjust if needed
}

variable "sender_email" {
  type = string
  default = ""
}

# RECIPIENTS JSON string: e.g. [{"email":"a@x.com","name":"A"}]
variable "recipients_json" {
  type    = string
  default = "[]"
}

variable "ses_region" {
  type    = string
  default = ""
}

variable "body_text" {
  type    = string
  default = "Reminder: Practice DSA for 30 minutes today!"
}
