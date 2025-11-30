🚀 AWS DSA Reminder — Terraform + Lambda + SES

A simple Terraform-based automation that deploys an AWS Lambda function which sends daily DSA reminder emails using Amazon SES, triggered by EventBridge (cron schedule).


📦 Architecture (Simple Overview)

flowchart LR
  A[EventBridge Daily Rule] --> B[Lambda - Node.js]
  B --> C[SES - Send Email]
  B --> D[CloudWatch Logs]

🛠️ Technologies

- Terraform — Infrastructure as Code
- AWS Lambda (Node.js 18) — Email sender
- Amazon SES — Email delivery
- EventBridge — Daily scheduler

⚙️ Terraform Deployment Workflow
1. Build Lambda Package
    make all
Creates lambda.zip from the lambda/ folder.

2. Deploy Infrastructure
    cd terraform
    terraform init
    terraform plan -out plan.tfplan
    terraform apply "plan.tfplan"


