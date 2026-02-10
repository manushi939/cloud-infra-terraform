data "terraform_remote_state" "main-stack" {
  backend = "s3"
  config = {
    bucket  = "${var.remote_bucket_name}"
    key     = "${var.region}/${var.project_name}/main-stack/terraform.tfstate"
    region  = "${var.region}"
    profile = "${var.profile}"
  }
}
locals {
  aws_eks_cluster_endpoint      = data.terraform_remote_state.main-stack.outputs.aws_eks_cluster_endpoint
  aws_eks_cluster_name          = data.terraform_remote_state.main-stack.outputs.aws_eks_cluster_name
  aws_eks_cluster_certificate   = data.terraform_remote_state.main-stack.outputs.aws_eks_cluster_certificate
  karpenter_controller_role_arn = data.terraform_remote_state.main-stack.outputs.karpenter_controller_role_arn
  eks_node_group_role_name      = data.terraform_remote_state.main-stack.outputs.eks_node_group_role_name
  alb_controller_role_arn       = data.terraform_remote_state.main-stack.outputs.alb_controller_role_arn
  external_dns_role_arn         = data.terraform_remote_state.main-stack.outputs.external_dns_role_arn
  aws_vpc_id                    = data.terraform_remote_state.main-stack.outputs.aws_vpc_id

  efs_driver_role_arn = data.terraform_remote_state.main-stack.outputs.efs_driver_role_arn
  security_groups_id  = data.terraform_remote_state.main-stack.outputs.security_groups_id

  subnet_public_1a_id = data.terraform_remote_state.main-stack.outputs.subnet_public_1a_id
  subnet_public_1b_id = data.terraform_remote_state.main-stack.outputs.subnet_public_1b_id
}
data "aws_eks_cluster_auth" "eks_cluster_auth" {
  name = local.aws_eks_cluster_name
}

