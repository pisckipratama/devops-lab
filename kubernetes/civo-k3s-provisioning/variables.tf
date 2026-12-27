variable "civo_region" {
  description = "Civo region to provision into. JKT1 is Jakarta."
  type        = string
  default     = "JKT1"
}

variable "civo_credentials_file" {
  description = "Path to a Civo credentials file. Null uses CIVO_TOKEN or the Civo CLI config."
  type        = string
  default     = null
}

variable "network_name" {
  description = "Name of the network (VPC)."
  type        = string
  default     = "piscki-kube"
}

variable "network_cidr" {
  description = "IPv4 CIDR block of the network."
  type        = string
  default     = "10.10.30.0/24"

  validation {
    condition     = can(cidrnetmask(var.network_cidr))
    error_message = "Must be a valid IPv4 CIDR block, e.g. 10.10.30.0/24."
  }
}

variable "cluster_name" {
  description = "Name of the k3s cluster."
  type        = string
  default     = "piscki-kube"
}

variable "kubernetes_version" {
  description = "k3s version. Pinned so that upgrades are always deliberate. List versions with: civo kubernetes versions"
  type        = string
  default     = "1.36.7-k3s1"
}

variable "node_size" {
  description = "Civo size of each node. g4s.kube.medium is 2 vCPU, 4 GB RAM and 50 GB disk."
  type        = string
  default     = "g4s.kube.medium"
}

variable "node_count" {
  description = "Number of nodes."
  type        = number
  default     = 2
}

variable "api_allowed_cidrs" {
  description = "CIDRs allowed to reach the Kubernetes API (6443), e.g. [\"203.0.113.10/32\"]. Required, and cannot be open to everyone."
  type        = set(string)

  validation {
    condition     = length(var.api_allowed_cidrs) > 0 && alltrue([for cidr in var.api_allowed_cidrs : can(cidrnetmask(cidr))])
    error_message = "Provide at least one valid IPv4 CIDR block, e.g. [\"203.0.113.10/32\"]."
  }

  validation {
    condition     = alltrue([for cidr in var.api_allowed_cidrs : !endswith(cidr, "/0")])
    error_message = "The Kubernetes API must not be open to the whole internet. Use your own IP, e.g. [\"203.0.113.10/32\"]."
  }
}

variable "web_allowed_cidrs" {
  description = "CIDRs allowed to connect over HTTP (80) and HTTPS (443). Empty keeps both ports closed."
  type        = set(string)
  default     = []

  validation {
    condition     = alltrue([for cidr in var.web_allowed_cidrs : can(cidrnetmask(cidr))])
    error_message = "Every entry must be a valid IPv4 CIDR block, e.g. 0.0.0.0/0."
  }
}

variable "tags" {
  description = "Tags for the cluster."
  type        = list(string)
  default     = ["lab", "terraform"]
}
