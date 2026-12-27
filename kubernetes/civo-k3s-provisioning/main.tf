module "network" {
  source = "./modules/network"

  name    = var.network_name
  cidr_v4 = var.network_cidr
}

module "firewall" {
  source = "./modules/firewall"

  name       = "${var.cluster_name}-fw"
  network_id = module.network.id

  ingress_rules = {
    kube-api = {
      port_range = "6443"
      # The network itself is included so nodes can always reach the API.
      cidrs = setunion(var.api_allowed_cidrs, [var.network_cidr])
    }
    http = {
      port_range = "80"
      cidrs      = var.web_allowed_cidrs
    }
    https = {
      port_range = "443"
      cidrs      = var.web_allowed_cidrs
    }
  }
}

module "k3s_cluster" {
  source = "./modules/k3s-cluster"

  name               = var.cluster_name
  kubernetes_version = var.kubernetes_version
  network_id         = module.network.id
  firewall_id        = module.firewall.id
  node_size          = var.node_size
  node_count         = var.node_count
  tags               = var.tags
}
