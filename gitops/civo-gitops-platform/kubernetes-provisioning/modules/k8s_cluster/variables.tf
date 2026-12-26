variable "cluster_name" {
  description = "Name of the Civo Kubernetes cluster"
  type        = string
}

variable "region" {
  description = "Civo region (e.g., LON1, FRA1, NYC1, PHX1)"
  type        = string
}

variable "node_size" {
  description = "Instance size for worker nodes (e.g., g4s.kube.medium)"
  type        = string
  default     = "g4s.kube.medium" # 2 vCPU, 4GB RAM - ideal for labs
}

variable "node_count" {
  description = "Number of worker nodes in the default pool"
  type        = number
  default     = 2
}

variable "kubernetes_version" {
  description = "Civo K3s version (run 'civo kubernetes versions' to list)"
  type        = string
  default     = "1.35.0-k3s1"
}

variable "allowed_api_cidrs" {
  description = "List of CIDRs allowed to reach the Kubernetes API (6443). Restrict to your IP in prod."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "tags" {
  description = "Tags applied to cluster resources"
  type        = list(string)
  default     = ["terraform", "managed"]
}