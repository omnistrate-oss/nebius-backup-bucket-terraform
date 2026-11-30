terraform {
  required_version = ">= 1.5"
  required_providers {
    nebius = {
      source  = "terraform-provider.storage.eu-north1.nebius.cloud/nebius/nebius"
      version = ">= 0.5.308"
    }
  }
}

# Omnistrate supplies the Nebius credentials from the serviceAccountID,
# publicKeyID and privateKeyPEM fields of the plan's terraformConfigurations.
provider "nebius" {}
