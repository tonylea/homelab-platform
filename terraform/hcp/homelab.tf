data "tfe_project" "homelab" {
  name = "homelab"
}

data "tfe_oauth_client" "github" {
  organization     = "deadrobot"
  service_provider = "github"
}

resource "tfe_agent_pool" "homelab" {
  name = "homelab"
}
