# Variables
variable "name_prefix" {
  description = "Name to prefix on all resources. E.g. name of vpc = {your prefix}-VPC"
  type        = string
  default     = "tf"
}

variable "aws_region" {
  description = "The AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

# Providers
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Main

# Trust policy for EC2 to assume the role
data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

# IAM Role
resource "aws_iam_role" "workstation_role" {
  name               = "${var.name_prefix}-workstation-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json
}

# DCV License S3 Policy
resource "aws_iam_policy" "dcv_license_s3" {
  name   = "${var.name_prefix}-dcv-license-s3-policy"
  policy = file("${path.module}/dcv-license-s3-allow-read.json")
}

# NVIDIA S3 Policy
resource "aws_iam_policy" "nvidia_s3" {
  name   = "${var.name_prefix}-nvidia-s3-policy"
  policy = file("${path.module}/nvidia-s3-allow-read.json")
}

# Attach policies to role
resource "aws_iam_role_policy_attachment" "dcv_license_s3" {
  role       = aws_iam_role.workstation_role.name
  policy_arn = aws_iam_policy.dcv_license_s3.arn
}

resource "aws_iam_role_policy_attachment" "nvidia_s3" {
  role       = aws_iam_role.workstation_role.name
  policy_arn = aws_iam_policy.nvidia_s3.arn
}

resource "aws_iam_role_policy_attachment" "ssm_managed_instance_core" {
  role       = aws_iam_role.workstation_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Instance Profile
resource "aws_iam_instance_profile" "workstation_profile" {
  name = "${var.name_prefix}-workstation-profile"
  role = aws_iam_role.workstation_role.name
}

# Outputs
output "role_arn" {
  description = "ARN of the IAM role"
  value       = aws_iam_role.workstation_role.arn
}

output "instance_profile_name" {
  description = "Name of the instance profile"
  value       = aws_iam_instance_profile.workstation_profile.name
}

output "instance_profile_arn" {
  description = "ARN of the instance profile"
  value       = aws_iam_instance_profile.workstation_profile.arn
}
