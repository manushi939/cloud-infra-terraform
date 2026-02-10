#Common
project_name = "sportspick"
region       = "us-west-2"
profile      = "sportspick"

#Remote Backend 
remote_bucket_name  = "sportspick-terraform-state-files"
dynamodb_table_name = "sportspick-terraform-state-locks"

#VPC Variables
vpc_cidr_block = "10.33.0.0/16"


# #S3 Variables
frontend_admin_bucket_name = "null"
db_backup_bucket_name      = "null"
media_bucket_name          = "null"


#Subnet Variables
cidr_block_public_1a = "10.33.0.0/17"
cidr_block_public_1b = "10.33.128.0/18"


# cidr_block_private_1a = "10.33.3.0/24"
# cidr_block_private_1b = "10.33.4.0/24"


az_1a = "us-west-2a"
az_1b = "us-west-2b"


# #EKS Variables
eks_version = "1.28"


# #NodeGroup
node_group_desired_size    = "1"
node_group_max_size        = "2"
node_group_min_size        = "1"
node_group_max_unavailable = "1"
node_group_instance_type   = "m5a.xlarge"
node_ebs_size              = 50


#ECR Repo
#ecr_repo_name = ["admin-panel", "app", "node-backend", "node-admin", "node", "node-notifications", "node-statics", "prize-distribution", "node-user-informations", "node-payments"]

#ALB Controller
alb_controller_version = "v2.5.1"

#Karpenter
karpenter_version = "0.37.0" 

#DataBase 
# mongodb_auth_password           = ""
# mongodb_persistence_volume_size = "10Gi" #make sure you enter Gi after volume size
# mysql_auth_password             = ""
# mysql_root_password             = ""
# mysql_persistence_volume_size   = "10Gi" #make sure you enter Gi after volume size
# redis_persistence_volume_size   = "8Gi"  #make sure you enter Gi after volume size


#Monitoring Stack
grafana_auth_pass = ""

#Karpenter Provisioners
jenkins_kp_instance_types = ["t3a.medium"]
jenkins_kp_node_ebs_size  = "25Gi"
default_kp_instance_types = ["t3a.medium"]
default_kp_node_ebs_size  = "25Gi"
