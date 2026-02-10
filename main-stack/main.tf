## tf.state file copy over the S3 Bucket
terraform {
  required_version = ">= 1.3.7"
  backend "s3" {
    bucket  = "sportspick-terraform-state-files"                #mention the S3 Bucket name created for remote backend
    key     = "us-west-2/sportspick/main-stack/terraform.tfstate" #replace fantasy-test with project name
    region  = "us-west-2"                                         #mention your region
    profile = "sportspick"                                         #mention the AWS profile name

    dynamodb_table = "sportspick-terraform-state-locks"
    encrypt        = true
  }
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">=4.48.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = ">=4.0.4"
    }
  }
}

# 1 - Create VPC
module "vpc" {
  source         = "./modules/vpc"
  project_name   = var.project_name
  vpc_cidr_block = var.vpc_cidr_block
}

# 2 - Create Subnets
module "subnets" {
  source       = "./modules/subnets"
  aws_vpc_id   = module.vpc.output_vpc_id
  project_name = var.project_name


  cidr_block_public_1a = var.cidr_block_public_1a
  cidr_block_public_1b = var.cidr_block_public_1b

  az_1a = var.az_1a
  az_1b = var.az_1b

  depends_on = [
    module.vpc
  ]
}

# 3 - Creating IGW
module "igw" {
  source       = "./modules/igw"
  aws_vpc_id   = module.vpc.output_vpc_id
  project_name = var.project_name

  depends_on = [
    module.subnets
  ]
}

# 4 - Create Route Tables
module "route_table" {
  source       = "./modules/route_table"
  igw_id       = module.igw.output_vpc_igw_id
  aws_vpc_id   = module.vpc.output_vpc_id
  project_name = var.project_name

  subnet_public_1a_id = module.subnets.output_subnet_public_1a_id
  subnet_public_1b_id = module.subnets.output_subnet_public_1b_id

  depends_on = [
    module.igw
  ]
}

# 5 - Create Security Group
module "security_group" {
  source       = "./modules/security_group"
  aws_vpc_id   = module.vpc.output_vpc_id
  project_name = var.project_name

  depends_on = [
    module.route_table
  ]
}

# 8 - Create IAM Policies
module "iam_policy" {
  source       = "./modules/iam_policy"
  project_name = var.project_name

  depends_on = [
    module.security_group
  ]
}

# 9 - Create IAM Roles
module "iam_role" {
  source                = "./modules/iam_role"
  ebs_driver_policy_arn = module.iam_policy.output_ebs_driver_policy_arn
  efs_driver_policy_arn = module.iam_policy.output_efs_driver_policy_arn
  project_name          = var.project_name
  depends_on = [
    module.iam_policy
  ]
}

# 10 - Create EKS Cluster
module "eks-cluster" {
  source           = "./modules/eks-cluster"
  eks_iam_role_arn = module.iam_role.output_eks_cluster_iam_role_arn
  project_name     = var.project_name
  eks_version      = var.eks_version

  subnet_public_1a_id = module.subnets.output_subnet_public_1a_id
  subnet_public_1b_id = module.subnets.output_subnet_public_1b_id
  eks_cluster_sg_id   = module.security_group.output_security_group_eks_cluster_id

  alb_controller_policy_arn       = module.iam_policy.output_alb_controller_policy_arn
  karpenter_controller_policy_arn = module.iam_policy.output_karpenter_controller_policy_arn
  external_dns_policy_arn         = module.iam_policy.output_external_dns_policy_arn
  efs_driver_policy_arn           = module.iam_policy.output_efs_driver_policy_arn

  depends_on = [
    module.iam_policy,
    module.iam_role
  ]
}

# 11 - Create Node Group
module "node_group" {
  source                  = "./modules/node_group"
  project_name            = var.project_name
  aws_eks_cluster_name    = module.eks-cluster.output_aws_eks_cluster_name
  eks_node_group_role     = module.iam_role.output_eks_node_group_role_arn
  aws_eks_cluster_version = module.eks-cluster.output_eks_cluster_version

  subnet_public_1a_id = module.subnets.output_subnet_public_1a_id
  subnet_public_1b_id = module.subnets.output_subnet_public_1b_id

  node_group_desired_size    = var.node_group_desired_size
  node_group_max_size        = var.node_group_max_size
  node_group_min_size        = var.node_group_min_size
  node_group_max_unavailable = var.node_group_max_unavailable
  node_group_instance_type   = var.node_group_instance_type
  node_ebs_size              = var.node_ebs_size

  depends_on = [
    module.eks-cluster
  ]
}

# 12 - Addons in EKS Cluster
module "eks_addons" {
  source               = "./modules/eks_addons"
  aws_eks_cluster_name = module.eks-cluster.output_aws_eks_cluster_name
  depends_on = [
    module.node_group
  ]
}

#14 - Create S3 Bucket
# module "s3" {
#   source                     = "./modules/s3"
#   frontend_admin_bucket_name = var.frontend_admin_bucket_name
#   db_backup_bucket_name      = var.db_backup_bucket_name
#   media_bucket_name          = var.media_bucket_name
# }
