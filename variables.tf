variable "region" {
    default = "eu-west-1"
}

variable "vpc_cidr" {
    default = "172.16.0.0/16"
}

variable "enable_dns_support" {
    default = "true"
}

variable "enable_dns_hostnames" {
    default = "true"
}

variable "preferred_number_of_public_subnets" {
    default = 2
}

variable "preferred_number_of_private_subnets" {
    default = 4
}

variable "name" {
    default = "ACS"
}

variable "tags" {
    description = "A map of tags to assign to the resource"
    type        = map(string)
    default     = {}
}

variable "environment" {
    default = "production"
}

variable "owner_email" {
    default = "infradev@company.com"
}

variable "managed_by" {
    default = "Terraform"
}

variable "billing_account" {
    default = "1234567890"
}

variable "domain_name" {
    default = "example.com"
    description = "Domain name for the application"
}

variable "ami" {
    type = string
    description = "AMI ID for EC2 instances"
    default = ""
}

variable "keypair" {
    type = string
    description = "Key pair name for EC2 instances"
}

variable "account_no" {
    type = number
    description = "AWS account number"
}

variable "db_username" {
    type = string
    description = "RDS master username"
}

variable "db_password" {
    type = string
    description = "RDS master password"
    sensitive = true
}