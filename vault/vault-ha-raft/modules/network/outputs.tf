output "id" {
  description = "ID of the network."
  value       = civo_network.this.id
}

output "cidr_v4" {
  description = "IPv4 CIDR block of the network."
  value       = civo_network.this.cidr_v4
}
