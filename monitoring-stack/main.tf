terraform {
  required_version = ">= 1.3.7"
  backend "s3" {
    bucket  = "sportspick-terraform-state-files"                      #mention the S3 Bucket name created for remote backend
    key     = "us-west-2/sportspick/monitoring-stack/terraform.tfstate" #replace fantasy-test with project name
    region  = "us-west-2"                                               #mention your region
    profile = "sportspick"                                               #mention the AWS profile name

    dynamodb_table = "sportspick-terraform-state-locks"
    encrypt        = true
  }
}

#KPS Deploy in Cluster

resource "helm_release" "kps" {
  name             = "kps"
  chart            = "./kube-prometheus-stack"
  namespace        = "monitoring"
  create_namespace = true

  set {
    name  = "grafana.adminPassword"
    value = var.grafana_auth_pass
  }
}

resource "helm_release" "loki-stack" {
  name             = "loki"
  chart            = "./loki-stack"
  namespace        = "monitoring"
  create_namespace = true

}