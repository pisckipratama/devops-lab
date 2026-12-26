terraform {
  required_version = ">= 1.6.0"

  required_providers {
    civo = {
      source  = "civo/civo"
      version = "~> 1.1"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

# Reads CIVO_TOKEN automatically from your shell environment variable
provider "civo" {
  region = var.region
}