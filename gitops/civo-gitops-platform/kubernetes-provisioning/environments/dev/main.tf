module "dev_cluster" {
  source = "../../modules/k8s_cluster"

  cluster_name      = var.cluster_name
  region            = var.region
  node_size         = "g4s.kube.medium"
  node_count        = 2
  allowed_api_cidrs = [var.my_public_ip_cidr]
  tags              = ["env:dev", "owner:devops", "managed-by:terraform"]
}

# Automatically save kubeconfig locally with strict 0600 file permissions
resource "local_sensitive_file" "kubeconfig" {
  content         = module.dev_cluster.kubeconfig
  filename        = "${path.module}/kubeconfig-${var.cluster_name}.yaml"
  file_permission = "0600"
}