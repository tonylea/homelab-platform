locals {
  workspaces = {
    terrakube = {
      service_account = "terrakube-workspace-terrakube-ro"
    }
    unifi = {
      service_account = "hcp-workspace-unifi-ro"
    }
    cloudflare = {
      service_account = "hcp-workspace-cloudflare-rw"
    }
    grafana = {
      service_account = "hcp-workspace-grafana-rw"
    }
  }
}
