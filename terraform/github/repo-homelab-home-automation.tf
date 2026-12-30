module "homelab_home_automation" {
  source = "./modules/category-repo"

  name                 = "homelab-home-automation"
  description          = "Helm charts, Terraform and Ansible that run a smart home on Kubernetes: Home Assistant, the Zigbee, Matter and ESPHome services that connect its devices, and music around the house"
  template_repository  = github_repository.template_homelab_category.name
  onepassword_vault_id = data.onepassword_vault.homelab.uuid
  base_domain          = local.base_domain
  infra_domain         = local.infra_domain
}
