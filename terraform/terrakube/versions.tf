terraform {
  required_version = "1.11.3"

  required_providers {
    onepassword = {
      source  = "1Password/onepassword"
      version = "3.4.1"
    }
    terrakube = {
      source  = "terrakube-io/terrakube"
      version = "0.35.1"
    }
  }
}
