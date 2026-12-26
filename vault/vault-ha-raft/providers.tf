# The API token is never stored here. The provider reads it from CIVO_TOKEN
# or from the Civo CLI credentials file.
provider "civo" {
  region           = var.civo_region
  credentials_file = var.civo_credentials_file
}
