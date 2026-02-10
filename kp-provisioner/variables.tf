variable "region" { type = string }
variable "profile" { type = string }
variable "project_name" { type = string }
variable "remote_bucket_name" { type = string }
variable "jenkins_kp_instance_types" {
  type = list(string)
}
variable "jenkins_kp_node_ebs_size" {
  type = string
}
variable "default_kp_instance_types" {
  type = list(string)
}
variable "default_kp_node_ebs_size" {
  type = string
}
