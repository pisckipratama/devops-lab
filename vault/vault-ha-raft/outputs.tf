output "network_id" {
  description = "ID of the Civo network."
  value       = module.network.id
}

output "firewall_id" {
  description = "ID of the Civo firewall."
  value       = module.firewall.id
}

output "instances" {
  description = "Private and public IPs of each instance."
  value = {
    for name, vm in merge({ jumphost = module.jumphost }, module.instance) : name => {
      private_ip = vm.private_ip
      public_ip  = vm.public_ip
    }
  }
}
