data "civo_disk_image" "this" {
  filter {
    key    = "name"
    values = [var.image]
  }
}

resource "civo_instance" "this" {
  hostname           = var.hostname
  size               = var.size
  disk_image         = data.civo_disk_image.this.diskimages[0].id
  network_id         = var.network_id
  firewall_id        = var.firewall_id
  initial_user       = var.initial_user
  sshkey_id          = var.sshkey_id
  write_password     = false # keep the generated password out of state
  public_ip_required = var.public_ip ? "create" : "none"
  script             = var.script
  tags               = var.tags

  # A refreshed Civo image gets a new ID; don't let that affect running VMs.
  # The init script only runs at creation, and Civo can't change it afterwards.
  # To apply a new OS or script on purpose, recreate the VM with
  # `terraform apply -replace`. Civo fills in volume_type by itself.
  lifecycle {
    ignore_changes = [disk_image, script, volume_type]
  }
}
