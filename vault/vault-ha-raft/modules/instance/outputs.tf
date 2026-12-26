output "id" {
  description = "ID of the instance."
  value       = civo_instance.this.id
}

output "private_ip" {
  description = "Private IP address."
  value       = civo_instance.this.private_ip
}

output "public_ip" {
  description = "Public IP address, if one is assigned."
  value       = civo_instance.this.public_ip
}
