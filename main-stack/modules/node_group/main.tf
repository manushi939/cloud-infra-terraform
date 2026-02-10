resource "aws_eks_node_group" "aws_eks_node_group" {
  cluster_name    = var.aws_eks_cluster_name
  node_group_name = "${var.project_name}-node-group-1a"
  node_role_arn   = var.eks_node_group_role
  version         = var.aws_eks_cluster_version
  subnet_ids      = [var.subnet_public_1a_id]


  scaling_config {
    desired_size = var.node_group_desired_size
    max_size     = var.node_group_max_size
    min_size     = var.node_group_min_size
  }
  update_config {
    max_unavailable = var.node_group_max_unavailable
  }

  # Optional: Allow external changes without Terraform plan difference
  lifecycle {
    ignore_changes = [scaling_config[0].desired_size]
  }

  #Optional config
  ami_type       = "AL2_x86_64"
  capacity_type  = "ON_DEMAND"
  disk_size      = var.node_ebs_size
  instance_types = ["${var.node_group_instance_type}"]

  tags = {
    "Name" = "${var.project_name}_Node_group",
    "Type" = "${var.node_group_instance_type}"
  }

  # taint {
  #   key    = "Environment"
  #   value  = "dev-stage"
  #   effect = "NO_SCHEDULE"
  # }

  # labels = {
  #   "Environment" = "dev-stage"
  # }
}

resource "aws_eks_node_group" "aws_eks_node_group_1b" {
  cluster_name    = var.aws_eks_cluster_name
  node_group_name = "${var.project_name}-node-group-1b"
  node_role_arn   = var.eks_node_group_role
  version         = var.aws_eks_cluster_version
  subnet_ids      = [var.subnet_public_1b_id]
    labels = {
    jenkins = "true"
  }

  scaling_config {
    desired_size = var.node_group_desired_size
    max_size     = var.node_group_max_size
    min_size     = var.node_group_min_size
  }
  update_config {
    max_unavailable = var.node_group_max_unavailable
  }

  # Optional: Allow external changes without Terraform plan difference
  lifecycle {
    ignore_changes = [scaling_config[0].desired_size]
  }

  #Optional config
  ami_type       = "AL2_x86_64"
  capacity_type  = "ON_DEMAND"
  disk_size      = var.node_ebs_size
  instance_types = ["${var.node_group_instance_type}"]

  tags = {
    "Name" = "${var.project_name}_Node_group",
    "Type" = "${var.node_group_instance_type}"
  }

  # taint {
  #   key    = "Environment"
  #   value  = "dev-stage"
  #   effect = "NO_SCHEDULE"
  # }

  # labels = {
  #   "Environment" = "dev-stage"
  # }
}