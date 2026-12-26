variable "hostname" {
  description = "Instance hostname."
  type        = string
}

variable "size" {
  description = "Civo instance size, e.g. g4s.small (see `civo size ls`)."
  type        = string
}

variable "image" {
  description = "Disk image name, e.g. ubuntu-resolute (see `civo diskimage ls`)."
  type        = string
}

variable "network_id" {
  description = "ID of the network to attach to."
  type        = string
}

variable "firewall_id" {
  description = "ID of the firewall to apply."
  type        = string
}

variable "initial_user" {
  description = "User created on the instance for logging in."
  type        = string
  default     = "civo"
}

variable "sshkey_id" {
  description = "ID of the SSH key allowed to log in. Null makes Civo generate a random password instead."
  type        = string
  default     = null
}

variable "public_ip" {
  description = "Whether to assign a public IP."
  type        = bool
  default     = false
}

variable "script" {
  description = "Init script, run once as root when the instance is created."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags shown on the instance in Civo."
  type        = set(string)
  default     = []
}
