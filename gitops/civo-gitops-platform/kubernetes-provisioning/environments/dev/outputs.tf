output "cluster_endpoint" {
  value = module.dev_cluster.cluster_endpoint
}

output "connect_command" {
  description = "Run this command to start using kubectl"
  value       = "export KUBECONFIG=${abspath(path.module)}/kubeconfig-${var.cluster_name}.yaml && kubectl get nodes"
}