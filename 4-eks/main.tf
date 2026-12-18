resource "aws_key_pair" "eks" {
  key_name   = "eks"
  public_key = file(pathexpand("~/.ssh/eks.pub"))
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "21.30.2"

  # Cluster configuration
  name               = "${var.project_name}-${var.environment}"
  kubernetes_version = "1.32"

  # API endpoint
  endpoint_public_access = true

  # EKS Addons
  addons = {
    coredns                = {}
    eks-pod-identity-agent = {}
    kube-proxy             = {}
    vpc-cni                = {}
  }

  # Network configuration
  vpc_id                   = data.aws_ssm_parameter.vpc_id.value
  subnet_ids               = local.private_subnet_id
  control_plane_subnet_ids = local.private_subnet_id

  # Control plane security group
  create_security_group = false
  security_group_id     = local.eks_control_plane_sg_id

  # Node security group
  create_node_security_group = false
  node_security_group_id     = local.node_sg_id

  # EKS Managed Node Groups
  eks_managed_node_groups = {
    green = {
      min_size     = 2
      max_size     = 10
      desired_size = 2

      instance_types = ["t3.medium"]

      iam_role_additional_policies = {
        AmazonEBSCSIDriverPolicy = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"

        AmazonElasticFileSystemFullAccess = "arn:aws:iam::aws:policy/AmazonElasticFileSystemFullAccess"

        ElasticLoadBalancingFullAccess = "arn:aws:iam::aws:policy/ElasticLoadBalancingFullAccess"
      }

      key_name = aws_key_pair.eks.key_name
    }
  }

  # Give cluster creator administrator permissions
  enable_cluster_creator_admin_permissions = true

  # Tags
  tags = var.common_tags
}
