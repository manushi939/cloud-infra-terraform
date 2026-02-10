#Other Variables
variable "aws_vpc_id" {
  type = string
}
variable "project_name" {
  type = string
}
variable "igw_id" {
  type = string
}
# variable "ngw_id" {
#   type = string
# }

#Public Subnet IDs
variable "subnet_public_1a_id" {
  type = string
}
variable "subnet_public_1b_id" {
  type = string
}

# #Private Subnet IDs
# variable "subnet_private_1a_id" {
#   type = string
# }
# variable "subnet_private_1b_id" {
#   type = string
# }