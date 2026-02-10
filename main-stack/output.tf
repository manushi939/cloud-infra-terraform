#EKS Cluster Params
output "aws_eks_cluster_name" { value = module.eks-cluster.output_aws_eks_cluster_name }
output "aws_eks_cluster_endpoint" { value = module.eks-cluster.output_aws_eks_cluster_endpoint }
output "aws_eks_cluster_id" { value = module.eks-cluster.output_aws_eks_cluster_id }
output "aws_eks_cluster_certificate" { value = module.eks-cluster.output_aws_eks_cluster_certificate }
output "oidc_url" { value = module.eks-cluster.output_oidc_provider_url }
output "oidc_arn" { value = module.eks-cluster.output_oidc_provider_arn }

#NodeGroup Params
output "eks_node_group_role_name" { value = module.iam_role.output_eks_node_group_role_name }

#VPC Params
output "aws_vpc_id" { value = module.vpc.output_vpc_id }

#Subnet Params
# output "subnet_private_1a_id" { value = module.subnets.output_subnet_private_1a_id }
# output "subnet_private_1b_id" { value = module.subnets.output_subnet_private_1b_id }
output "subnet_public_1a_id" { value = module.subnets.output_subnet_public_1a_id }
output "subnet_public_1b_id" { value = module.subnets.output_subnet_public_1b_id }

#IAM Role ARNs for Helm softwares
output "alb_controller_role_arn" { value = module.eks-cluster.output_alb_controller_role_arn }
output "karpenter_controller_role_arn" { value = module.eks-cluster.output_karpenter_controller_role_arn }
output "external_dns_role_arn" { value = module.eks-cluster.output_external_dns_role_arn }
output "efs_driver_role_arn" { value = module.eks-cluster.output_efs_driver_role_arn }

#SG ID
output "security_groups_id" { value = module.security_group.output_security_group_eks_cluster_id }