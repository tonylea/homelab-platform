locals {
  workspaces = {
    terrakube = {
      service_account = "terrakube-workspace-terrakube-ro"
    }
    aws = {
      service_account = "terrakube-workspace-aws-ro"
    }
  }
}
