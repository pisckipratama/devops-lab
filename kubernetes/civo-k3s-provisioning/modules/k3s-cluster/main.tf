resource "civo_kubernetes_cluster" "this" {
  name               = var.name
  cluster_type       = "k3s"
  kubernetes_version = var.kubernetes_version
  cni                = var.cni
  network_id         = var.network_id
  firewall_id        = var.firewall_id
  tags               = join(" ", var.tags)

  # Keep the admin kubeconfig out of the Terraform state.
  # Fetch it with the Civo CLI instead (see the README).
  write_kubeconfig = false

  pools {
    label      = var.node_pool_name
    size       = var.node_size
    node_count = var.node_count
  }
}
