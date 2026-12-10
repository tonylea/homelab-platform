terraform {
  required_version = "1.11.3"

  cloud {
    organization = "deadrobot"

    workspaces {
      project = "homelab"
      name    = "hcp"
    }
  }

  required_providers {
    onepassword = {
      source  = "1Password/onepassword"
      version = "3.4.1"
    }
    tfe = {
      source  = "hashicorp/tfe"
      version = "0.83.0"
    }
  }
}
