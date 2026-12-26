resource "civo_firewall" "this" {
  name       = var.name
  network_id = var.network_id

  # Civo's default rules open every port, so define all rules here instead.
  create_default_rules = false

  dynamic "ingress_rule" {
    for_each = var.ingress_rules

    content {
      label      = ingress_rule.key
      protocol   = ingress_rule.value.protocol
      port_range = ingress_rule.value.port_range
      cidr       = ingress_rule.value.cidrs
      action     = "allow"
    }
  }

  # Allow outbound traffic (package installs, DNS, NTP).
  dynamic "egress_rule" {
    for_each = toset(["tcp", "udp"])

    content {
      label      = "all-${egress_rule.value}"
      protocol   = egress_rule.value
      port_range = "1-65535"
      cidr       = ["0.0.0.0/0"]
      action     = "allow"
    }
  }
}
