apiVersion: karpenter.sh/v1alpha5
kind: Provisioner
metadata:
  name: jenkins-provisioner
  labels:
    app: jenkins
spec:
  consolidation:
    enabled: true
  labels:
    app: jenkins
    pv: jenkins
    jenkins: 'true'    
  kubeletConfiguration:
    imageGCHighThresholdPercent: 80
    imageGCLowThresholdPercent: 50
  requirements:
    - key: karpenter.sh/capacity-type         # optional, set to on-demand by default, spot if both are listed
      operator: In
      values: ["on-demand"]
    - key: "kubernetes.io/arch" # If not included, the webhook for the AWS Cloud Provider will default to amd64
      operator: In
      values: ["amd64"]
    - key: "node.kubernetes.io/instance-type"
      operator: In
      values: [${jenkins_kp_instance_types}]
  limits:
    resources:
      cpu: 500                               # optional, recommended to limit total provisioned CPUs
      memory: 500Gi
  provider:
    blockDeviceMappings:
    - deviceName: /dev/xvda
      ebs:
        volumeSize: ${jenkins_kp_node_ebs_size}
        volumeType: gp3                                    # optional, recommended to use instead of `provider`
    securityGroupSelector:
      aws-ids: ${security_groups_id}
    subnetSelector:
      aws-ids: "${subnet_public_1a_id}, ${subnet_public_1b_id}"
  #ttlSecondsAfterEmpty: 60                    # optional, but never scales down if not set
  ttlSecondsUntilExpired: 2592000
  taints:
    - key: "pv"
      value: "jenkins"
      effect: "PreferNoSchedule"
    - effect: NoSchedule
      key: jenkins
      value: 'true'      