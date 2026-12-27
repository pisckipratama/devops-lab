output "cluster_id" {
  description = "ID of the cluster."
  value       = module.k3s_cluster.id
}

output "api_endpoint" {
  description = "URL of the Kubernetes API server."
  value       = module.k3s_cluster.api_endpoint
}

output "kubernetes_version" {
  description = "k3s version of the cluster."
  value       = module.k3s_cluster.kubernetes_version
}

output "network_id" {
  description = "ID of the network."
  value       = module.network.id
}

output "kubeconfig_command" {
  description = "Command that merges the cluster credentials into ~/.kube/config and switches to them."
  value       = "civo kubernetes config ${module.k3s_cluster.name} --region ${var.civo_region} --save --switch"
}
