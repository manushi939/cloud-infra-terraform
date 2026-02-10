output "output_ebs_driver_policy_arn" {
  value = aws_iam_policy.ebs_driver_policy.arn
}
output "output_alb_controller_policy_arn" {
  value = aws_iam_policy.alb_controller_policy.arn
}
output "output_karpenter_controller_policy_arn" {
  value = aws_iam_policy.karpenter_controller_policy.arn
}
output "output_external_dns_policy_arn" {
  value = aws_iam_policy.external_dns_policy.arn
}
output "output_efs_driver_policy_arn" {
  value = aws_iam_policy.efs_driver_policy.arn
}
