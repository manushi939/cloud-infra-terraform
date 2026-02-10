variable "project_name" {
  type = string
}
variable "eks_iam_role_arn" {
  type = string
}

#EKS Version
variable "eks_version" {
  type = string
}

#Public Subnet IDs
variable "subnet_public_1a_id" {
  type    = string
  default = "null"
}
variable "subnet_public_1b_id" {
  type    = string
  default = "null"
}

# #Private Subnet IDs
# variable "subnet_private_1a_id" {
#   type    = string
#   default = "null"
# }
# variable "subnet_private_1b_id" {
#   type    = string
#   default = "null"
# }

#EKS Cluster SG ID
variable "eks_cluster_sg_id" {
  type = string
}
variable "alb_controller_policy_arn" {
  type = string
}
variable "karpenter_controller_policy_arn" {
  type = string
}
variable "external_dns_policy_arn" {
  type = string
}
variable "efs_driver_policy_arn" {
  type = string
}
