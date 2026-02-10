terraform {
  required_version = ">= 1.3.7"
  backend "s3" {
    bucket  = "sportspick-terraform-state-files"             #mention the S3 Bucket name created for remote backend
    key     = "us-west-2/sportspick/jenkins/terraform.tfstate" #replace fantasy-test with project name
    region  = "us-west-2"                                      #mention your region
    profile = "sportspick"                                      #mention the AWS profile name

    dynamodb_table = "sportspick-terraform-state-locks"
    encrypt        = true
  }
}

#Create Service Account for EFS-CSI-Controller-sa
resource "kubernetes_service_account" "efs_csi_controller_sa" {
  metadata {
    name      = "efs-csi-controller-sa"
    namespace = "kube-system"

    labels = {
      "app.kubernetes.io/name" = "aws-efs-csi-driver"
    }

    annotations = {
      "eks.amazonaws.com/role-arn" = local.efs_driver_role_arn
    }
  }
}
//------------------------------------------------------------------------------------------
#EFS file system
resource "aws_efs_file_system" "jenkins_fs" {
  creation_token   = "${var.project_name}-jenkins_fs"
  encrypted        = true
  performance_mode = "generalPurpose"
  throughput_mode  = "bursting"

  tags = {
    Name = "${var.project_name}-EFS"
  }
  depends_on = [
    kubernetes_service_account.efs_csi_controller_sa
  ]
}

#Create EFS Access Point
resource "aws_efs_access_point" "jenkins_ap" {
  file_system_id = aws_efs_file_system.jenkins_fs.id
  posix_user {
    uid = 1000
    gid = 1000
  }
  root_directory {
    path = "/jenkins"
    creation_info {
      owner_uid   = 1000
      owner_gid   = 1000
      permissions = 777
    }
  }
  depends_on = [
    aws_efs_file_system.jenkins_fs
  ]
}

#Security Group For EFS
resource "aws_security_group" "efs_mount_sg" {
  name        = "efs_mount_sg"
  description = "Amazon EFS for EKS, SG for mount target"
  vpc_id      = local.aws_vpc_id

  ingress {
    description = "TLS from VPC"
    from_port   = 2049
    to_port     = 2049
    protocol    = "tcp"
    # cidr_blocks      = [aws_vpc.jenkins_vpc.cidr_block]
    cidr_blocks = [var.vpc_cidr_block]
    # ipv6_cidr_blocks = [aws_vpc.jenkins_vpc.ipv6_cidr_block]
  }

  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  tags = {
    Name = "${var.project_name}-efs-sg"
  }
  depends_on = [
    aws_efs_access_point.jenkins_ap
  ]
}

#EFS Mount Target
resource "aws_efs_mount_target" "jenkins_mt1" {
  file_system_id  = aws_efs_file_system.jenkins_fs.id
  subnet_id       = local.subnet_public_1a_id
  security_groups = [aws_security_group.efs_mount_sg.id]

  depends_on = [
    aws_security_group.efs_mount_sg
  ]
}

resource "aws_efs_mount_target" "jenkins_mt2" {
  file_system_id  = aws_efs_file_system.jenkins_fs.id
  subnet_id       = local.subnet_public_1b_id
  security_groups = [aws_security_group.efs_mount_sg.id]

  depends_on = [
    aws_efs_mount_target.jenkins_mt1
  ]
}

//------------------------------------------------------------------------------------------
#Creating PV for Jenkins
resource "helm_release" "Persistent-Volume" {
  name             = "persistent-volume"
  chart            = "./Persistent-Volume"
  namespace        = "jenkins"
  create_namespace = true
  set {
    name  = "volumehandle"
    value = "${aws_efs_file_system.jenkins_fs.id}::${aws_efs_access_point.jenkins_ap.id}"
  }
  depends_on = [
    aws_efs_mount_target.jenkins_mt2
  ]
}

//------------------------------------------------------------------------------------------
#Installing EFS-CSI-Driver in Cluster
resource "helm_release" "aws-efs-csi-driver" {
  name       = "aws-efs-csi-driver"
  repository = "https://kubernetes-sigs.github.io/aws-efs-csi-driver/"
  chart      = "aws-efs-csi-driver"
  namespace  = "kube-system"
  depends_on = [
    kubernetes_service_account.efs_csi_controller_sa,
    helm_release.Persistent-Volume
  ]
  set {
    name  = "controller.serviceAccount.name"
    value = "efs-csi-controller-sa"
  }
  set {
    name  = "controller.serviceAccount.create"
    value = "false"
  }
  set {
    name  = "image.repository"
    value = format("602401143452.dkr.ecr.%s.amazonaws.com/eks/aws-efs-csi-driver", var.region)
  }
}

//------------------------------------------------------------------------------------------
#Installing jenkins in Cluster

resource "helm_release" "jenkins" {
  name       = "jenkins"
  repository = "https://charts.jenkins.io/"
  chart      = "jenkins"
  namespace  = "jenkins"
  version = "5.0.1"
  depends_on = [
    helm_release.aws-efs-csi-driver,
    helm_release.Persistent-Volume
  ]

  values = [
    file("${path.module}/values.yaml")
  ]
}