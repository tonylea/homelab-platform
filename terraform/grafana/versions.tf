terraform {
  required_version = "1.11.3"

  cloud {
    organization = "deadrobot"

    workspaces {
      project = "homelab"
      name    = "grafana"
    }
  }

  required_providers {
    grafana = {
      source  = "grafana/grafana"
      version = "4.57.0"
    }
    onepassword = {
      source  = "1Password/onepassword"
      version = "3.4.1"
    }
  }
}
