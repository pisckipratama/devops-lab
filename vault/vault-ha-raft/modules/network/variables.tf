variable "name" {
  description = "Network name (label in Civo)."
  type        = string
}

variable "cidr_v4" {
  description = "IPv4 CIDR block. Null lets Civo choose one."
  type        = string
  default     = null
}
