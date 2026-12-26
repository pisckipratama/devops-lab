output "cluster_id" {
  description = "Unique ID of the Civo Kubernetes cluster"
  value       = civo_kubernetes_cluster.this.id
}

output "cluster_endpoint" {
  description = "Public API endpoint URL of the cluster"
  value       = civo_kubernetes_cluster.this.api_endpoint
}

output "kubeconfig" {
  description = "Raw kubeconfig YAML to connect via kubectl"
  value       = civo_kubernetes_cluster.this.kubeconfig
  sensitive   = true # Prevents secrets from printing in CI/CD logs
}

output "network_id" {
  description = "ID of the isolated private network"
  value       = civo_network.this.id
}