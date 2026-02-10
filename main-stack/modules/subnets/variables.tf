#Public Subnet Variables
variable "cidr_block_public_1a" {
  type = string
}

variable "cidr_block_public_1b" {
  type = string
}

//-----------------------------------------------------------------------------

# #Private Subnet Variables
# variable "cidr_block_private_1a" {
#   type = string
# }

# variable "cidr_block_private_1b" {
#   type = string
# }

//-----------------------------------------------------------------------------
#AZ Varibales
variable "az_1a" {
  type = string
}

variable "az_1b" {
  type = string
}

//-----------------------------------------------------------------------------
#Other Variables
variable "aws_vpc_id" {
  type        = string
  description = "AWS VPC ID"
}

variable "project_name" {
  type = string
}