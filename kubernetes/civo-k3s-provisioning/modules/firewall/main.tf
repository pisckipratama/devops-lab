resource "civo_firewall" "this" {
  name       = var.name
  network_id = var.network_id

  # Civo's default rules open every port, so define all rules here instead.
  create_default_rules = false

  # Rules without any CIDR are skipped, which keeps the port closed.
  dynamic "ingress_rule" {
    for_each = { for label, rule in var.ingress_rules : label => rule if length(rule.cidrs) > 0 }

    content {
      label      = ingress_rule.key
      protocol   = ingress_rule.value.protocol
      port_range = ingress_rule.value.port_range
      cidr       = ingress_rule.value.cidrs
      action     = "allow"
    }
  }

  # Allow outbound traffic (image pulls, DNS, NTP).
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
