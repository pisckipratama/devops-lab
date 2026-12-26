locals {
  ubuntu_26_04 = "ubuntu-resolute"
  debian_13    = "debian-13"

  # On every VM, in addition to the tags set per VM below.
  common_tags = ["dev"]

  # Creates ~/.ssh/id_ed25519 and id_ed25519.pub on each new VM.
  init_script = templatefile("${path.module}/scripts/init.sh.tftpl", { user = "civo" })

  # VMs that log in with a password, keyed by hostname. They get no public IP
  # unless public_ip = true. Civo assigns their private IPs: fixed ones
  # (private_ipv4) are not supported in JKT1.
  # Log in as "civo" with the password Civo generates. Show it with
  # `civo instance password <hostname>`; it is not saved in Terraform state.
  instances = {
    # 2 CPU, 4 GB
    vault-01 = { size = "g4s.medium", image = local.ubuntu_26_04, tags = ["vault"] }
    vault-02 = { size = "g4s.medium", image = local.ubuntu_26_04, tags = ["vault"] }
    vault-03 = { size = "g4s.medium", image = local.ubuntu_26_04, tags = ["vault"] }

    # 1 CPU, 2 GB
    db-01  = { size = "g4s.small", image = local.ubuntu_26_04, tags = ["db"] }
    app-01 = { size = "g4s.small", image = local.ubuntu_26_04, tags = ["app"] }

    # 1 CPU, 2 GB. Public entry point: the firewall allows ports 80 and 443.
    vault-haproxy = { size = "g4s.small", image = local.ubuntu_26_04, tags = ["haproxy"], public_ip = true }
  }
}

data "civo_ssh_key" "this" {
  name = var.ssh_key_name
}

# The only VM that uses the SSH key.
module "jumphost" {
  source = "./modules/instance"

  hostname    = "jumphost"
  size        = "g4s.xsmall" # 1 CPU, 1 GB
  image       = local.debian_13
  public_ip   = true
  tags        = local.common_tags
  network_id  = module.network.id
  firewall_id = module.firewall.id
  script      = local.init_script
  sshkey_id   = data.civo_ssh_key.this.id
}

module "instance" {
  source   = "./modules/instance"
  for_each = local.instances

  hostname    = each.key
  size        = each.value.size
  image       = each.value.image
  tags        = concat(local.common_tags, each.value.tags)
  public_ip   = try(each.value.public_ip, false)
  network_id  = module.network.id
  firewall_id = module.firewall.id
  script      = local.init_script

  # Civo always gives the first VM in a network a public IP, so the jumphost
  # must be created before these.
  depends_on = [module.jumphost]
}
