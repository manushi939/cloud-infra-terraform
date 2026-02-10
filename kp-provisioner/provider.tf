provider "aws" {
  region  = var.region
  profile = var.profile
}

#Provider definitions for helm packages
provider "helm" {

  kubernetes {
    host                   = local.aws_eks_cluster_endpoint
    cluster_ca_certificate = base64decode(local.aws_eks_cluster_certificate)

    exec {
      api_version = "client.authentication.k8s.io/v1beta1"
      args        = ["eks", "get-token", "--cluster-name", local.aws_eks_cluster_name, "--profile", var.profile]
      command     = "aws"
    }
    token = data.aws_eks_cluster_auth.eks_cluster_auth.token
  }
}

provider "kubernetes" {

  host                   = local.aws_eks_cluster_endpoint
  cluster_ca_certificate = base64decode(local.aws_eks_cluster_certificate)

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    args        = ["eks", "get-token", "--cluster-name", local.aws_eks_cluster_name]
    command     = "aws"
  }

  token = data.aws_eks_cluster_auth.eks_cluster_auth.token
}

provider "kubectl" {

  host                   = local.aws_eks_cluster_endpoint
  cluster_ca_certificate = base64decode(local.aws_eks_cluster_certificate)
  load_config_file       = false
  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    args        = ["eks", "get-token", "--cluster-name", local.aws_eks_cluster_name]
    command     = "aws"
  }

  token = data.aws_eks_cluster_auth.eks_cluster_auth.token
}
