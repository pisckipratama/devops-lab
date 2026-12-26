terraform {
  required_providers {
    civo = {
      source  = "civo/civo"
      version = "~> 1.1"
    }
  }
}

# 1. Isolated Private Network (Equivalent to an AWS VPC)
resource "civo_network" "this" {
  label  = "${var.cluster_name}-net"
  region = var.region
}

# 2. Strict Default-Deny Firewall (Equivalent to an AWS Security Group)
# Setting create_default_rules = false ensures nothing is exposed accidentally.
resource "civo_firewall" "this" {
  name                 = "${var.cluster_name}-fw"
  network_id           = civo_network.this.id
  region               = var.region
  create_default_rules = false

  # Allow HTTP ingress for Ingress-NGINX / LoadBalancer
  ingress_rule {
    label      = "allow-http"
    protocol   = "tcp"
    port_range = "80"
    cidr       = ["0.0.0.0/0"]
    action     = "allow"
  }

  # Allow HTTPS ingress for TLS traffic
  ingress_rule {
    label      = "allow-https"
    protocol   = "tcp"
    port_range = "443"
    cidr       = ["0.0.0.0/0"]
    action     = "allow"
  }

  # Allow Kubernetes API Server access (kubectl)
  ingress_rule {
    label      = "allow-k8s-api"
    protocol   = "tcp"
    port_range = "6443"
    cidr       = var.allowed_api_cidrs
    action     = "allow"
  }

  # Allow all outbound traffic so nodes can pull container images & updates
  egress_rule {
    label      = "allow-all-egress"
    protocol   = "tcp"
    port_range = "1-65535"
    cidr       = ["0.0.0.0/0"]
    action     = "allow"
  }
}

# 3. Managed Kubernetes Cluster (K3s)
resource "civo_kubernetes_cluster" "this" {
  name               = var.cluster_name
  region             = var.region
  network_id         = civo_network.this.id
  firewall_id        = civo_firewall.this.id
  kubernetes_version = var.kubernetes_version
  cni                = "cilium" # Best practice: eBPF-based CNI for NetworkPolicies & observability
  tags               = join(" ", var.tags)

  # Exclude Civo's default Traefik so you can install Ingress-NGINX via GitOps/Helm
#   applications = "-Traefik-v2-nodeport"

  pools {
    label      = "general-pool"
    size       = var.node_size
    node_count = var.node_count
  }

  # Lifecycle guard: create replacement node pool before destroying old one on upgrades
  lifecycle {
    create_before_destroy = true
  }
}