module "homelab_media" {
  source = "./modules/category-repo"

  name                 = "homelab-media"
  description          = "The homelab's media apps"
  template_repository  = github_repository.template_homelab_category.name
  onepassword_vault_id = data.onepassword_vault.homelab.uuid
  base_domain          = local.base_domain
  infra_domain         = local.infra_domain
}
