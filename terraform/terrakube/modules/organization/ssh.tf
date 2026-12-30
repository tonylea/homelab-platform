
resource "terrakube_ssh" "homelab_platform" {
  organization_id        = terrakube_organization.homelab.id
  name                   = local.ssh_key_name
  ssh_type               = "ed25519"
  private_key_wo         = var.ssh_private_key
  private_key_wo_version = 1
}

resource "terrakube_ssh" "category_repo" {
  for_each = var.category_repo_names

  organization_id        = terrakube_organization.homelab.id
  name                   = each.key
  ssh_type               = "ed25519"
  private_key_wo         = var.category_repo_ssh_private_keys[each.key]
  private_key_wo_version = 1
}
