output "id" {
  description = "ID of the cluster."
  value       = civo_kubernetes_cluster.this.id
}

output "name" {
  description = "Name of the cluster."
  value       = civo_kubernetes_cluster.this.name
}

output "api_endpoint" {
  description = "URL of the Kubernetes API server."
  value       = civo_kubernetes_cluster.this.api_endpoint
}

output "kubernetes_version" {
  description = "k3s version of the cluster."
  value       = civo_kubernetes_cluster.this.kubernetes_version
}
