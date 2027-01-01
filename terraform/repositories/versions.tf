terraform {
  required_version = "1.11.3"

  required_providers {
    github = {
      source  = "integrations/github"
      version = "6.13.0"
    }
    onepassword = {
      source  = "1Password/onepassword"
      version = "3.4.1"
    }
    terrakube = {
      source  = "terrakube-io/terrakube"
      version = "0.35.1"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "4.4.2"
    }
  }
}
