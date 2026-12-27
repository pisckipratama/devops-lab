terraform {
  required_version = ">= 1.14.0"

  required_providers {
    civo = {
      source  = "civo/civo"
      version = ">= 1.5, < 2.0"
    }
  }
}
