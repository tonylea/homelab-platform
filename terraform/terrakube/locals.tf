locals {
  category_repos = toset([
    "homelab-media",
    "homelab-home-automation",
  ])

  workspaces = {
    terrakube = {
      service_account = "terrakube-workspace-terrakube-ro"
    }
    aws = {
      service_account = "terrakube-workspace-aws-ro"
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
    semaphore = {
      service_account = "hcp-workspace-semaphore-ro"
    }
    github = {
      service_account = "hcp-workspace-github-rw"
    }
  }
}
