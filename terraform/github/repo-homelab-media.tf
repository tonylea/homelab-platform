module "homelab_media" {
  source = "./modules/category-repo"

  name                 = "homelab-media"
  description          = "Helm charts, Terraform and Ansible that run a home media library on Kubernetes: finding, organising and streaming films, TV, music, books, comics and retro games"
  template_repository  = github_repository.template_homelab_category.name
  onepassword_vault_id = data.onepassword_vault.homelab.uuid
  base_domain          = local.base_domain
  infra_domain         = local.infra_domain
}
