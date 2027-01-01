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
    repositories = {
      service_account = "hcp-workspace-github-rw"
    }
    homelab-media = {
      service_account = "hcp-workspace-unifi-ro"
      repository_name = "homelab-media"
      folder          = "/terraform"
    }
  }

  workspace_sources = {
    for name, workspace in local.workspaces : name => {
      repository_name = try(workspace.repository_name, "homelab-platform")
      folder          = try(workspace.folder, "/terraform/${name}")
    }
  }
}
