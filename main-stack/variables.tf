#Main & Common
variable "region" { type = string }
variable "project_name" { type = string }
variable "profile" { type = string }

#VPC 
variable "vpc_cidr_block" { type = string }

#Subnets
variable "cidr_block_public_1a" { type = string }
variable "cidr_block_public_1b" { type = string }

variable "az_1a" { type = string }
variable "az_1b" { type = string }

#EKS
variable "eks_version" { type = string }

#Node_Group
variable "node_group_desired_size" { type = string }
variable "node_group_max_size" { type = string }
variable "node_group_min_size" { type = string }
variable "node_group_max_unavailable" { type = string }
variable "node_group_instance_type" { type = string }
variable "node_ebs_size" { type = string }

#S3 Bucket
variable "frontend_admin_bucket_name" { type = string }
variable "db_backup_bucket_name" { type = string }
variable "media_bucket_name" { type = string }

