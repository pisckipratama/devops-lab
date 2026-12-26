variable "civo_region" {
  description = "Civo region to provision into."
  type        = string
  default     = "JKT1"
}

variable "civo_credentials_file" {
  description = "Path to a Civo credentials file. Null uses CIVO_TOKEN or the Civo CLI config."
  type        = string
  default     = null
}

variable "network_name" {
  description = "Name of the network."
  type        = string
  default     = "vault-labnet"
}

variable "network_cidr" {
  description = "IPv4 CIDR block of the network."
  type        = string
  default     = "10.10.20.0/24"

  validation {
    condition     = can(cidrnetmask(var.network_cidr))
    error_message = "Must be a valid IPv4 CIDR block, e.g. 10.10.20.0/24."
  }
}

variable "firewall_name" {
  description = "Name of the firewall."
  type        = string
  default     = "vault-labnet"
}

variable "ssh_allowed_cidrs" {
  description = "CIDRs allowed to connect over SSH (22). Restrict to your own IP, e.g. [\"203.0.113.10/32\"]."
  type        = set(string)
  default     = ["0.0.0.0/0"]
}

variable "http_allowed_cidrs" {
  description = "CIDRs allowed to connect over HTTP (80)."
  type        = set(string)
  default     = ["0.0.0.0/0"]
}

variable "https_allowed_cidrs" {
  description = "CIDRs allowed to connect over HTTPS (443)."
  type        = set(string)
  default     = ["0.0.0.0/0"]
}

variable "ssh_key_name" {
  description = "Name of an SSH key already uploaded to Civo, used to log in to the jumphost."
  type        = string
  default     = "piscki-mac"
}
