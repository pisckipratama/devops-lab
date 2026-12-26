module "network" {
  source = "./modules/network"

  name    = var.network_name
  cidr_v4 = var.network_cidr
}

module "firewall" {
  source = "./modules/firewall"

  name       = var.firewall_name
  network_id = module.network.id

  ingress_rules = {
    ssh = {
      port_range = "22"
      cidrs      = var.ssh_allowed_cidrs
    }
    http = {
      port_range = "80"
      cidrs      = var.http_allowed_cidrs
    }
    https = {
      port_range = "443"
      cidrs      = var.https_allowed_cidrs
    }
  }
}
