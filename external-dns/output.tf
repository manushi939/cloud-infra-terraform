# output "eks_oidc_provider_arn" {
#   value = data.aws_iam_openid_connect_provider.oidc_provider.arn
# }
# # output "instance_profile" {
# #   value = data.aws_iam_instance_profile.instance_profile.roles[0].name
# # }
# output "eks_node_group_role_name" {
#   value = data.aws_iam_role.node_group_role.name
# }
# resource "aws_iam_instance_profile" "karpenter2" {
#   name = "${data.aws_iam_role.node_group_role.name}"
#   role = data.aws_iam_role.node_group_role.name
# }
# output "instance_profile" {
#   value = aws_iam_instance_profile.karpenter2.unique_id
# }