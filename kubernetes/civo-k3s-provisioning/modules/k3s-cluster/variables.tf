variable "name" {
  description = "Cluster name."
  type        = string
}

variable "kubernetes_version" {
  description = "Civo k3s version, e.g. 1.36.7-k3s1."
  type        = string

  validation {
    condition     = can(regex("^\\d+\\.\\d+\\.\\d+-k3s\\d+$", var.kubernetes_version))
    error_message = "Must be a full Civo k3s version, e.g. 1.36.7-k3s1."
  }
}

variable "cni" {
  description = "Cluster network plugin. Cannot be changed after the cluster is created."
  type        = string
  default     = "cilium"

  validation {
    condition     = contains(["cilium", "flannel"], var.cni)
    error_message = "Must be cilium or flannel."
  }
}

variable "network_id" {
  description = "ID of the network the cluster runs in."
  type        = string
}

variable "firewall_id" {
  description = "ID of the firewall attached to the cluster. Must belong to the same network."
  type        = string
}

variable "node_pool_name" {
  description = "Label of the node pool."
  type        = string
  default     = "default-pool"
}

variable "node_size" {
  description = "Civo size of each node."
  type        = string
}

variable "node_count" {
  description = "Number of nodes in the pool."
  type        = number

  validation {
    condition     = var.node_count >= 1 && floor(var.node_count) == var.node_count
    error_message = "Must be a whole number of at least 1."
  }
}

variable "tags" {
  description = "Tags for the cluster. Tags cannot contain spaces."
  type        = list(string)
  default     = []
}
