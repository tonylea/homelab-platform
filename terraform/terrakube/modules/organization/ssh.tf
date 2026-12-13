
resource "terrakube_ssh" "homelab_platform" {
  organization_id        = terrakube_organization.homelab.id
  name                   = local.ssh_key_name
  ssh_type               = "ed25519"
  private_key_wo         = var.ssh_private_key
  private_key_wo_version = 1
}
