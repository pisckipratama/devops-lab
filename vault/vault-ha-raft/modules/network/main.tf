resource "civo_network" "this" {
  label   = var.name
  cidr_v4 = var.cidr_v4
}
