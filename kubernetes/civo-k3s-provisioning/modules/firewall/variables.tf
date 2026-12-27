variable "name" {
  description = "Firewall name."
  type        = string
}

variable "network_id" {
  description = "ID of the network the firewall belongs to."
  type        = string
}

variable "ingress_rules" {
  description = "Inbound traffic to allow, keyed by rule label. Anything not listed is not allowed."
  type = map(object({
    port_range = string
    protocol   = optional(string, "tcp")
    cidrs      = set(string)
  }))

  validation {
    condition     = length(var.ingress_rules) > 0
    error_message = "At least one ingress rule is required."
  }
}
