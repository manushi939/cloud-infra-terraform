terraform {
  required_version = ">= 1.3.7"
  backend "s3" {
    bucket  = "sportspick-terraform-state-files"                    #mention the S3 Bucket name created for remote backend
    key     = "us-west-2/sportspick/kp-provisioner/terraform.tfstate" #replace fantasy-test with project name
    region  = "us-west-2"                                             #mention your region
    profile = "sportspick"                                             #mention the AWS profile name

    dynamodb_table = "sportspick-terraform-state-locks"
    encrypt        = true
  }
  required_providers {
    kubectl = {
      source  = "gavinbunney/kubectl"
      version = ">= 1.7.0"
    }
  }
}

#Replace AWSNodeTemplete and Provisioner Templete for Karpenter v0.27.1
resource "kubectl_manifest" "provisioner" {
  yaml_body = file("${path.module}/provisioners-kp.yaml")
}

resource "kubectl_manifest" "awsnodetemplates" {
  yaml_body = file("${path.module}/awsnodetemplates-kp.yaml")
}

resource "kubectl_manifest" "eks-matrics-server" {
  yaml_body = file("${path.module}/eks-matrics-server.yaml")
}

#Deploy Jenkins Provisioner
data "template_file" "jenkins-provisioner" {
  template = file("${path.module}/jenkins-provisioner.yaml.tpl")

  vars = {
    security_groups_id        = local.security_groups_id
    subnet_public_1a_id       = local.subnet_public_1a_id
    subnet_public_1b_id       = local.subnet_public_1b_id
    jenkins_kp_instance_types = join(", ", formatlist("\"%s\"", var.jenkins_kp_instance_types))
    jenkins_kp_node_ebs_size  = var.jenkins_kp_node_ebs_size

    # ... Add more variables here ...
  }
}
data "kubectl_file_documents" "jenkins-provisioner" {
  content = data.template_file.jenkins-provisioner.rendered
}

resource "kubectl_manifest" "jenkins-provisioner" {
  for_each  = { for v in data.kubectl_file_documents.jenkins-provisioner.documents : sha1(v) => v }
  yaml_body = each.value
}


#Deploy Default Provisioner
data "template_file" "default-provisioner" {
  template = file("${path.module}/default-provisioner.yaml.tpl")

  vars = {
    security_groups_id        = local.security_groups_id
    subnet_public_1a_id       = local.subnet_public_1a_id
    subnet_public_1b_id       = local.subnet_public_1b_id
    default_kp_instance_types = join(", ", formatlist("\"%s\"", var.default_kp_instance_types))
    default_kp_node_ebs_size  = var.default_kp_node_ebs_size
    # ... Add more variables here ...
  }
}
data "kubectl_file_documents" "default-provisioner" {
  content = data.template_file.default-provisioner.rendered
}

resource "kubectl_manifest" "default-provisioner" {
  for_each  = { for v in data.kubectl_file_documents.default-provisioner.documents : sha1(v) => v }
  yaml_body = each.value
}