terraform {
  required_version = ">= 1.3.7"
  backend "s3" {
    bucket  = "sportspick-terraform-state-files"                    #mention the S3 Bucket name created for remote backend
    key     = "us-west-2/sportspick/alb-controller/terraform.tfstate" #replace fantasy-test with project name
    region  = "us-west-2"                                             #mention your region
    profile = "sportspick"                                             #mention the AWS profile name

    dynamodb_table = "sportspick-terraform-state-locks"
    encrypt        = true
  }
}

resource "kubernetes_service_account" "aws-load-balancer-controller" {
  metadata {
    name      = "aws-load-balancer-controller"
    namespace = "kube-system"
    labels = {
      "app.kubernetes.io/name"      = "aws-load-balancer-controller"
      "app.kubernetes.io/component" = "controller"
    }
    annotations = {
      "eks.amazonaws.com/role-arn" = local.alb_controller_role_arn
    }
  }
}

resource "helm_release" "aws_load-balancer-controller" {
  depends_on = [
    kubernetes_service_account.aws-load-balancer-controller
  ]
  name = "aws-load-balancer-controller"


  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  namespace  = "kube-system"

  set {
    name  = "clusterName"
    value = local.aws_eks_cluster_name
  }
  set {
    name  = "serviceAccount.name"
    value = "aws-load-balancer-controller"
  }
  set {
    name  = "serviceAccount.create"
    value = "false"
  }
  set {
    name  = "image.repository"
    value = format("602401143452.dkr.ecr.%s.amazonaws.com/amazon/aws-load-balancer-controller", var.region)
  }
  set {
    name  = "image.tag"
    value = var.alb_controller_version
  }
}