# Runs offline against a mocked provider: no credentials, no cost.
mock_provider "civo" {
  # The provider only accepts UUIDs as IDs.
  mock_resource "civo_network" {
    defaults = { id = "11111111-1111-1111-1111-111111111111" }
  }

  mock_resource "civo_firewall" {
    defaults = { id = "22222222-2222-2222-2222-222222222222" }
  }
}

variables {
  api_allowed_cidrs = ["203.0.113.10/32"]
}

run "defaults_match_requirements" {
  command = apply

  assert {
    condition     = var.civo_region == "JKT1"
    error_message = "The region must be Jakarta."
  }

  assert {
    condition     = var.network_name == "piscki-kube"
    error_message = "The network must be named piscki-kube."
  }

  assert {
    condition     = var.node_size == "g4s.kube.medium" && var.node_count == 2
    error_message = "The cluster must have two nodes with 2 vCPU and 4 GB RAM."
  }
}

run "firewall_opens_only_the_api_by_default" {
  command = apply

  module {
    source = "./modules/firewall"
  }

  variables {
    name       = "test"
    network_id = "11111111-1111-1111-1111-111111111111"
    ingress_rules = {
      kube-api = { port_range = "6443", cidrs = ["203.0.113.10/32"] }
      http     = { port_range = "80", cidrs = [] }
    }
  }

  assert {
    condition     = [for rule in civo_firewall.this.ingress_rule : rule.port_range] == ["6443"]
    error_message = "Rules without CIDRs must not open a port."
  }
}

run "rejects_public_api" {
  command = plan

  variables {
    api_allowed_cidrs = ["0.0.0.0/0"]
  }

  expect_failures = [var.api_allowed_cidrs]
}
