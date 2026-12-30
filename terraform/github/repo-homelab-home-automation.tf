module "homelab_home_automation" {
  source = "./modules/category-repo"

  name                 = "homelab-home-automation"
  description          = "The homelab's home automation apps"
  template_repository  = github_repository.template_homelab_category.name
  onepassword_vault_id = data.onepassword_vault.homelab.uuid
  base_domain          = local.base_domain
  infra_domain         = local.infra_domain
}
