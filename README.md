# Automate Infrastructure With IaC using Terraform-102

This project demonstrates how to create AWS VPC and Subnets using Terraform Infrastructure as Code (IaC), progressing from hard-coded values to dynamic, reusable configuration.

## Project Overview

We will create:
- 1 VPC with DNS support
- 2 Public subnets in different availability zones
- Dynamic configuration using variables and data sources

## Prerequisites

- AWS CLI configured with appropriate credentials
- Terraform CLI installed
- Visual Studio Code or any text editor

## Step-by-Step Implementation

### Step 1: Create Project Structure

Create a folder called `PBL` and navigate to it:
```cmd
mkdir PBL
cd PBL
```

### Step 2: Create Initial main.tf with Hard-coded Values

Create `main.tf` file with AWS provider and VPC resource:

```hcl
provider "aws" {
    region = "eu-central-1"
}

# Create VPC
resource "aws_vpc" "main" {
    cidr_block           = "172.16.0.0/16"
    enable_dns_support   = "true"
    enable_dns_hostnames = "true"
}
```

### Step 3: Initialize Terraform

Download necessary plugins for Terraform:
```cmd
terraform init
```

![Terraform Init Screenshot](screenshots/terraform-init-screenshot.png)

### Step 4: Plan and Apply VPC

Check what Terraform intends to create:
```cmd
terraform plan
```

![Terraform Plan Screenshot](screenshots/terraform-plan-screenshot.png)

Apply the configuration:
```cmd
terraform apply
```

**Observation:** Notice the creation of `terraform.tfstate` and `terraform.tfstate.lock.info` files.

![Terraform Lock & State Screenshot](screenshots/terraform-lock-state-screenshot.png)

### Step 5: Verify VPC Creation

Check the VPC in AWS Console:

![VPC on AWS Console Screenshot](screenshots/vpc-aws-console-screenshot.png)

### Step 6: Add Hard-coded Subnets

Add two public subnets to `main.tf`:

```hcl
# Create public subnet1
resource "aws_subnet" "public1" {
    vpc_id                  = aws_vpc.main.id
    cidr_block              = "172.16.0.0/24"
    map_public_ip_on_launch = true
    availability_zone       = "eu-central-1a"
}

# Create public subnet2
resource "aws_subnet" "public2" {
    vpc_id                  = aws_vpc.main.id
    cidr_block              = "172.16.1.0/24"
    map_public_ip_on_launch = true
    availability_zone       = "eu-central-1b"
}
```

Apply the changes:
```cmd
terraform apply
```

![VPC and Hard-coded Subnet Creation Screenshot](screenshots/vpc-hardcoded-subnet-creation-screenshot.png)

### Step 7: Verify Subnets in AWS Console

![Hard-coded Subnet on AWS Console Screenshot](screenshots/hardcoded-subnet-aws-console-screenshot.png)

### Step 8: Destroy Hard-coded Infrastructure

Before refactoring, destroy the current infrastructure:
```cmd
terraform destroy
```

![Destroy Hard-coded Subnet and VPC Screenshot](screenshots/destroy-hardcoded-subnet-vpc-screenshot.png)

### Step 9: Refactor with Variables and Dynamic Configuration

Replace the entire `main.tf` content with dynamic configuration:

```hcl
# Get list of availability zones
data "aws_availability_zones" "available" {
    state = "available"
}

provider "aws" {
    region = var.region
}

# Create VPC
resource "aws_vpc" "main" {
    cidr_block = var.vpc_cidr
    enable_dns_support = var.enable_dns_support
    enable_dns_hostnames = var.enable_dns_hostnames
}

# Create public subnets
resource "aws_subnet" "public" {
    count = var.preferred_number_of_public_subnets == null ? length(data.aws_availability_zones.available.names) : var.preferred_number_of_public_subnets
    vpc_id = aws_vpc.main.id
    cidr_block = cidrsubnet(var.vpc_cidr, 4, count.index)
    map_public_ip_on_launch = true
    availability_zone = data.aws_availability_zones.available.names[count.index]
}
```

![Terraform Config Using Variables and Count Screenshot](screenshots/terraform-config-variables-count-screenshot.png)

### Step 10: Create variables.tf

Create `variables.tf` file:

```hcl
variable "region" {
    default = "eu-central-1"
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
```

### Step 11: Create terraform.tfvars

Create `terraform.tfvars` file:

```hcl
region = "eu-central-1"
vpc_cidr = "172.16.0.0/16"
enable_dns_support = "true"
enable_dns_hostnames = "true"
preferred_number_of_public_subnets = 2
```

### Step 12: Apply Dynamic Configuration

Apply the refactored configuration:
```cmd
terraform apply
```

![Terraform Apply Success for Dynamic Subnet and VPC Screenshot](screenshots/terraform-apply-success-dynamic-screenshot.png)

### Step 13: Verify Final File Structure

Check the complete project structure:

![Final File Structure Screenshot](screenshots/final-file-structure-screenshot.png)

## File Structure

```
PBL/
├── main.tf                           # Main configuration
├── variables.tf                      # Variable declarations
├── terraform.tfvars                  # Variable values
├── terraform.tfstate                 # Current infrastructure state
├── terraform.tfstate.backup          # State backup
├── .terraform/                       # Provider plugins
├── screenshots/                      # Project screenshots
│   ├── terraform-init-screenshot.png
│   ├── terraform-plan-screenshot.png
│   ├── terraform-lock-state-screenshot.png
│   ├── vpc-aws-console-screenshot.png
│   ├── vpc-hardcoded-subnet-creation-screenshot.png
│   ├── hardcoded-subnet-aws-console-screenshot.png
│   ├── destroy-hardcoded-subnet-vpc-screenshot.png
│   ├── terraform-config-variables-count-screenshot.png
│   ├── terraform-apply-success-dynamic-screenshot.png
│   └── final-file-structure-screenshot.png
└── README.md                         # Project documentation
```

## Key Improvements Achieved

### Before Refactoring (Problems):
- ❌ Hard-coded values (region, CIDR blocks, AZs)
- ❌ Multiple resource blocks for similar resources
- ❌ Not reusable across different environments
- ❌ Manual availability zone specification

### After Refactoring (Solutions):
- ✅ Variables for all configurable values
- ✅ Data sources to fetch availability zones dynamically
- ✅ `count` parameter for dynamic resource creation
- ✅ `cidrsubnet()` function for automatic CIDR calculation
- ✅ Organized file structure with separated concerns


## Key Terraform Concepts Learned

1. **Provider Configuration**: Setting up AWS provider
2. **Resource Creation**: VPC and subnet resources
3. **State Management**: Understanding terraform.tfstate
4. **Data Sources**: Fetching external information (AZs)
5. **Variables**: Making configuration reusable
6. **Functions**: Using `cidrsubnet()` and `length()`
7. **Count Parameter**: Creating multiple similar resources
8. **File Organization**: Separating variables and main config

## Testing the cidrsubnet Function

You can test how `cidrsubnet()` works:
```cmd
terraform console
cidrsubnet("172.16.0.0/16", 4, 0)
cidrsubnet("172.16.0.0/16", 4, 1)
exit
```

## Conclusion

This project successfully demonstrates Infrastructure as Code principles using Terraform. The final configuration is:
- **Dynamic**: Automatically adapts to different regions
- **Reusable**: Can be used across multiple environments
- **Maintainable**: Clean separation of concerns
- **Scalable**: Easy to modify number of subnets or regions

The infrastructure can now be easily deployed, modified, and destroyed programmatically, following DevOps best practices.