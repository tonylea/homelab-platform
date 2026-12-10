terraform {
  required_version = "1.11.3"

  cloud {
    organization = "deadrobot"

    workspaces {
      project = "homelab"
      name    = "cloudflare"
    }
  }

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.30.0"
    }
    onepassword = {
      source  = "1Password/onepassword"
      version = "3.4.1"
    }
  }
}
