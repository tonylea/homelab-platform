terraform {
  required_version = "1.11.3"

  cloud {
    organization = "deadrobot"

    workspaces {
      project = "homelab"
      name    = "semaphore"
    }
  }

  required_providers {
    github = {
      source  = "integrations/github"
      version = "6.13.0"
    }
    onepassword = {
      source  = "1Password/onepassword"
      version = "3.4.1"
    }
    semaphoreui = {
      source  = "semaphoreui/semaphore"
      version = "0.3.10"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "4.4.2"
    }
  }
}
