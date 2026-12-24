resource "aws_key_pair" "eks" {
  key_name   = "eks"
  # you can paste the public key directly like this
  #public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIL6ONJth+DzeXbU3oGATxjVmoRjPepdl7sBuPzzQT2Nc sivak@BOOK-I6CR3LQ85Q"
  public_key = file("~/.ssh/eks.pub")
  # ~ means windows home directory
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"


  cluster_name    = "${var.project_name}-${var.environment}"
  cluster_version = "1.31"

  cluster_endpoint_public_access  = true

  cluster_addons = {
    coredns                = {}
    eks-pod-identity-agent = {}
    kube-proxy             = {}
    vpc-cni                = {}
  }

  vpc_id                   = data.aws_ssm_parameter.vpc_id.value
  subnet_ids               = local.private_subnet_ids
  control_plane_subnet_ids = local.private_subnet_ids

  create_cluster_security_group = false
  cluster_security_group_id     = local.eks_control_plane_sg_id

  create_node_security_group = false
  node_security_group_id     = local.node_sg_id

  # the user which you used to create cluster will get admin access

  # EKS Managed Node Group(s)
  eks_managed_node_group_defaults = {
    instance_types = ["m6i.large", "m5.large", "m5n.large", "m5zn.large"]
  }

  eks_managed_node_groups = {
    blue = {
      min_size      = 2
      max_size      = 10
      desired_size  = 2
      #capacity_type = "SPOT"
      iam_role_additional_policies = {
        AmazonEBSCSIDriverPolicy          = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
        AmazonElasticFileSystemFullAccess = "arn:aws:iam::aws:policy/service-role/AmazonEFSCSIDriverPolicy"
        ElasticLoadBalancingFullAccess = "arn:aws:iam::aws:policy/ElasticLoadBalancingFullAccess"
      }
      # EKS takes AWS Linux 2 as it's OS to the nodes
      key_name = aws_key_pair.eks.key_name
    }
#     green = {
#       min_size      = 2
#       max_size      = 10
#       desired_size  = 2
#       #capacity_type = "SPOT"
#       iam_role_additional_policies = {
#         AmazonEBSCSIDriverPolicy          = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
#         AmazonElasticFileSystemFullAccess = "arn:aws:iam::aws:policy/AmazonElasticFileSystemFullAccess"
#         ElasticLoadBalancingFullAccess = "arn:aws:iam::aws:policy/ElasticLoadBalancingFullAccess"
#       }
#       # EKS takes AWS Linux 2 as it's OS to the nodes
#       key_name = aws_key_pair.eks.key_name
#     }
#   }

  # Cluster access entry
  # To add the current caller identity as an administrator
  enable_cluster_creator_admin_permissions = true

  tags = var.common_tags
}



# # --------------------------------------------------
# # SSH Key Pair
# # --------------------------------------------------

# resource "aws_key_pair" "eks" {
#   key_name   = "eks"
#   public_key = file(pathexpand("~/.ssh/eks.pub"))
# }


# # --------------------------------------------------
# # EKS Cluster
# # --------------------------------------------------

# module "eks" {
#   source  = "terraform-aws-modules/eks/aws"
#   version = "21.31.0"

#   # Cluster configuration
#   name               = "${var.project_name}-${var.environment}"
#   kubernetes_version = "1.32"

#   # API endpoint configuration
#   endpoint_public_access = true

#   # EKS Add-ons
#   addons = {
#     coredns                = {}
#     eks-pod-identity-agent = {}
#     kube-proxy             = {}
#     vpc-cni                = {}
#   }

#   # VPC and subnet configuration
#   vpc_id = data.aws_ssm_parameter.vpc_id.value

#   subnet_ids               = local.private_subnet_id
#   control_plane_subnet_ids = local.private_subnet_id

#   # Control plane security group
#   create_security_group = false
#   security_group_id     = local.eks_control_plane_sg_id

#   # Worker node security group
#   create_node_security_group = false
#   node_security_group_id     = local.node_sg_id

#   # ------------------------------------------------
#   # EKS Managed Node Groups
#   # ------------------------------------------------

#   eks_managed_node_groups = {
#     blue = {
#       name = "blue"

#       # EC2 instance configuration
#       instance_types = ["t3.medium"]

#       # Node group scaling configuration
#       min_size     = 3
#       max_size     = 10
#       desired_size = 3

#       # SSH access
#       key_name = aws_key_pair.eks.key_name

#       # IAM policies for worker nodes
#       iam_role_additional_policies = {
#         AmazonEBSCSIDriverPolicy = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"

#         AmazonElasticFileSystemFullAccess = "arn:aws:iam::aws:policy/AmazonElasticFileSystemFullAccess"

#         ElasticLoadBalancingFullAccess = "arn:aws:iam::aws:policy/ElasticLoadBalancingFullAccess"
#       }

#       # Attach EKS cluster primary security group
#       attach_cluster_primary_security_group = true
#     }
#   }

#   # ------------------------------------------------
#   # Cluster Administrator Permissions
#   # ------------------------------------------------

#   enable_cluster_creator_admin_permissions = true

#   # ------------------------------------------------
#   # Common Tags
#   # ------------------------------------------------

#   tags = var.common_tags
# }
