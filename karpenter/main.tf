terraform {
  required_version = ">= 1.3.7"
  backend "s3" {
    bucket  = "sportspick-terraform-state-files"               #mention the S3 Bucket name created for remote backend
    key     = "us-west-2/sportspick/karpenter/terraform.tfstate" #replace fantasy-test with project name
    region  = "us-west-2"                                        #mention your region
    profile = "sportspick"                                        #mention the AWS profile name

    dynamodb_table = "sportspick-terraform-state-locks"
    encrypt        = true
  }
}

resource "aws_iam_instance_profile" "karpenter" {
  name = "${var.project_name}-KarpenterNodeInstanceProfile"
  role = local.eks_node_group_role_name
}

resource "helm_release" "karpenter" {
  namespace        = "karpenter"
  create_namespace = true

  name       = "karpenter"
  repository = "oci://public.ecr.aws/karpenter"
  chart      = "karpenter"
  version    = var.karpenter_version

  set {
    name  = "serviceAccount.annotations.eks\\.amazonaws\\.com/role-arn"
    value = local.karpenter_controller_role_arn
  }

  set {
    name  = "settings.aws.clusterName"
    value = local.aws_eks_cluster_name
  }

  set {
    name  = "settings.aws.clusterEndpoint"
    value = local.aws_eks_cluster_endpoint
  }

  set {
    name  = "settings.aws.defaultInstanceProfile"
    value = aws_iam_instance_profile.karpenter.name
  }

  depends_on = [
    aws_iam_instance_profile.karpenter
  ]
}
