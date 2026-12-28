provider "aws" {
  region = var.region
}

variable "region" {
  description = "AWS region for the example."
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Unique name for the example SageMaker Studio Domain."
  type        = string
  default     = "example-studio-domain"
}

resource "aws_vpc" "example" {
  cidr_block           = "10.42.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
}

resource "aws_internet_gateway" "example" {
  vpc_id = aws_vpc.example.id
}

resource "aws_subnet" "example" {
  vpc_id                  = aws_vpc.example.id
  cidr_block              = "10.42.1.0/24"
  map_public_ip_on_launch = true
}

resource "aws_route_table" "example" {
  vpc_id = aws_vpc.example.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.example.id
  }
}

resource "aws_route_table_association" "example" {
  subnet_id      = aws_subnet.example.id
  route_table_id = aws_route_table.example.id
}

module "sagemaker_studio" {
  source = "../../"

  name          = var.name
  vpc_id        = aws_vpc.example.id
  subnet_ids    = [aws_subnet.example.id]
  user_profiles = ["analyst"]

  tags = {
    Environment = "example"
  }
}

output "domain_id" {
  value = module.sagemaker_studio.domain_id
}

output "domain_url" {
  value = module.sagemaker_studio.domain_url
}
