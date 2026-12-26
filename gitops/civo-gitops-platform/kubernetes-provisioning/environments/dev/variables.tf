variable "region" {
  type    = string
  default = "JKT1" # Frankfurt (or LON1 / NYC1 / PHX1)
}

variable "cluster_name" {
  type    = string
  default = "devops-lab-dev"
}

variable "my_public_ip_cidr" {
  description = "Your public IP in CIDR notation (e.g., 203.0.113.10/32)"
  type        = string
  default     = "0.0.0.0/0"
}