terraform {

  backend "s3" {
    bucket       = "esoung-tfstate-apse2-project"
    key          = "iam/terraform.tfstate"
    region       = "ap-southeast-2"
    encrypt      = true
    use_lockfile = true
  }
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ap-southeast-2"
}

data "aws_caller_identity" "current" {}

resource "aws_iam_role" "deployer" {
  name                 = "terraform-deployer"
  max_session_duration = 3600     # seconds; we want 1 hour

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:user/terraform-cli" }          # the ARN from your get-caller-identity output
      Action    = "sts:AssumeRole"
      Condition = { Bool = { "aws:MultiFactorAuthPresent" = "true" } }
    }]
  })
}

resource "aws_iam_role" "ec2-ssm" {
  name                 = "ec2-ssm"
  max_session_duration = 3600     

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ec2_ssm_core" {
  role       = aws_iam_role.ec2-ssm.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy" "terraform-deployer" {
  name = "terraform-deployer-permissions"
  role = aws_iam_role.deployer.name                                # reference: your deployer role's name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "BuildL21"
        Effect   = "Allow"
        Action   = ["ec2:*", "rds:*", "ssm:*",  "elasticloadbalancing:*"]   # the 4 prefixes from our table
        Resource = "*"
        Condition = { StringEquals = { "aws:RequestedRegion" = "ap-southeast-2" } }
      },
            {
        Sid      = "ListStateBucket"
        Effect   = "Allow"
        Action   = "s3:ListBucket"
        Resource = "arn:aws:s3:::esoung-tfstate-apse2-project"        
      },
      {
        Sid      = "StackStateFiles"
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]     
        Resource = "arn:aws:s3:::esoung-tfstate-apse2-project/stack/*"  
      },
            {
        Sid      = "PassEc2SsmRole"
        Effect   = "Allow"
        Action   = "iam:PassRole"
        Resource = aws_iam_role.ec2-ssm.arn     # the one role it may hand out
        Condition = { StringEquals = { "iam:PassedToService" = "ec2.amazonaws.com" } }
      }
    ]
  })
}

resource "aws_iam_user_policy_attachment" "cli_signin" {
  user       = "terraform-cli"
  policy_arn = "arn:aws:iam::aws:policy/SignInLocalDevelopmentAccess"
}