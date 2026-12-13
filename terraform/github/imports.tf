locals {
  ruleset_ids = {
    "ansible-role-k3s"                   = 26816916
    "ansible-role-linux-baseline"        = 26811915
    "ansible-role-longhorn-node"         = 26811919
    "ansible-role-raspberry-pi-baseline" = 26811914
    "ansible-role-ssh-hardening"         = 26811928
    "ansible-role-ufw-firewall"          = 26811916
    "ci-templates"                       = 26813491
    "helm-chart-audiobookshelf"          = 27206684
    "helm-chart-bazarr"                  = 27791325
    "helm-chart-bookshelf"               = 27791323
    "helm-chart-calibre-web-automated"   = 27242854
    "helm-chart-cloudflared"             = 28815623
    "helm-chart-esphome"                 = 28782786
    "helm-chart-flaresolverr"            = 27867305
    "helm-chart-ha-mcp"                  = 28812130
    "helm-chart-home-assistant"          = 28795090
    "helm-chart-kometa"                  = 27842056
    "helm-chart-komga"                   = 27270184
    "helm-chart-lidarr"                  = 27791342
    "helm-chart-matterjs-server"         = 28784940
    "helm-chart-mosquitto"               = 28789122
    "helm-chart-music-assistant"         = 28336492
    "helm-chart-mylar3"                  = 27791329
    "helm-chart-nzbhydra2"               = 27865421
    "helm-chart-phpmyadmin"              = 27264839
    "helm-chart-plex"                    = 27244435
    "helm-chart-prowlarr"                = 27865420
    "helm-chart-radarr"                  = 27791340
    "helm-chart-recyclarr"               = 27841600
    "helm-chart-romm"                    = 27250329
    "helm-chart-sabnzbd"                 = 27865408
    "helm-chart-sonarr"                  = 27791345
    "helm-chart-tautulli"                = 27715931
    "helm-chart-tdarr"                   = 28194827
    "helm-chart-tfc-agent"               = 28172103
    "helm-chart-transmission"            = 27865398
    "helm-chart-tubearchivist"           = 28001954
    "helm-chart-unpackerr"               = 27865411
    "helm-chart-unpoller"                = 27117939
    "helm-chart-zigbee2mqtt"             = 28791748
    "template-helm-chart"                = 27841248
    "template-homelab-category"          = 29063259
  }

  repositories_without_release_key = [
    "template-helm-chart",
    "template-homelab-category",
  ]

  release_key_repositories = setsubtract(keys(local.ruleset_ids), local.repositories_without_release_key)

  release_key_title   = "release"
  release_secret_name = "RELEASE_DEPLOY_KEY"
}

data "github_repository_deploy_keys" "release" {
  for_each = local.release_key_repositories

  repository = each.value

  lifecycle {
    postcondition {
      condition     = length([for key in self.keys : key if key.title == local.release_key_title]) == 1
      error_message = "${each.value} must have exactly one deploy key titled ${local.release_key_title}."
    }
  }
}

locals {
  release_key_ids = {
    for repo, deploy_keys in data.github_repository_deploy_keys.release :
    repo => one([for key in deploy_keys.keys : key.id if key.title == local.release_key_title])
  }
}

import {
  to = github_repository.ansible_role_k3s
  id = "ansible-role-k3s"
}

import {
  to = github_repository.ansible_role_linux_baseline
  id = "ansible-role-linux-baseline"
}

import {
  to = github_repository.ansible_role_longhorn_node
  id = "ansible-role-longhorn-node"
}

import {
  to = github_repository.ansible_role_raspberry_pi_baseline
  id = "ansible-role-raspberry-pi-baseline"
}

import {
  to = github_repository.ansible_role_ssh_hardening
  id = "ansible-role-ssh-hardening"
}

import {
  to = github_repository.ansible_role_ufw_firewall
  id = "ansible-role-ufw-firewall"
}

import {
  to = github_repository.ci_templates
  id = "ci-templates"
}

import {
  to = github_repository.helm_chart_audiobookshelf
  id = "helm-chart-audiobookshelf"
}

import {
  to = github_repository.helm_chart_bazarr
  id = "helm-chart-bazarr"
}

import {
  to = github_repository.helm_chart_bookshelf
  id = "helm-chart-bookshelf"
}

import {
  to = github_repository.helm_chart_calibre_web_automated
  id = "helm-chart-calibre-web-automated"
}

import {
  to = github_repository.helm_chart_cloudflared
  id = "helm-chart-cloudflared"
}

import {
  to = github_repository.helm_chart_esphome
  id = "helm-chart-esphome"
}

import {
  to = github_repository.helm_chart_flaresolverr
  id = "helm-chart-flaresolverr"
}

import {
  to = github_repository.helm_chart_ha_mcp
  id = "helm-chart-ha-mcp"
}

import {
  to = github_repository.helm_chart_home_assistant
  id = "helm-chart-home-assistant"
}

import {
  to = github_repository.helm_chart_kometa
  id = "helm-chart-kometa"
}

import {
  to = github_repository.helm_chart_komga
  id = "helm-chart-komga"
}

import {
  to = github_repository.helm_chart_lidarr
  id = "helm-chart-lidarr"
}

import {
  to = github_repository.helm_chart_matterjs_server
  id = "helm-chart-matterjs-server"
}

import {
  to = github_repository.helm_chart_mosquitto
  id = "helm-chart-mosquitto"
}

import {
  to = github_repository.helm_chart_music_assistant
  id = "helm-chart-music-assistant"
}

import {
  to = github_repository.helm_chart_mylar3
  id = "helm-chart-mylar3"
}

import {
  to = github_repository.helm_chart_nzbhydra2
  id = "helm-chart-nzbhydra2"
}

import {
  to = github_repository.helm_chart_phpmyadmin
  id = "helm-chart-phpmyadmin"
}

import {
  to = github_repository.helm_chart_plex
  id = "helm-chart-plex"
}

import {
  to = github_repository.helm_chart_prowlarr
  id = "helm-chart-prowlarr"
}

import {
  to = github_repository.helm_chart_radarr
  id = "helm-chart-radarr"
}

import {
  to = github_repository.helm_chart_recyclarr
  id = "helm-chart-recyclarr"
}

import {
  to = github_repository.helm_chart_romm
  id = "helm-chart-romm"
}

import {
  to = github_repository.helm_chart_sabnzbd
  id = "helm-chart-sabnzbd"
}

import {
  to = github_repository.helm_chart_sonarr
  id = "helm-chart-sonarr"
}

import {
  to = github_repository.helm_chart_tautulli
  id = "helm-chart-tautulli"
}

import {
  to = github_repository.helm_chart_tdarr
  id = "helm-chart-tdarr"
}

import {
  to = github_repository.helm_chart_tfc_agent
  id = "helm-chart-tfc-agent"
}

import {
  to = github_repository.helm_chart_transmission
  id = "helm-chart-transmission"
}

import {
  to = github_repository.helm_chart_tubearchivist
  id = "helm-chart-tubearchivist"
}

import {
  to = github_repository.helm_chart_unpackerr
  id = "helm-chart-unpackerr"
}

import {
  to = github_repository.helm_chart_unpoller
  id = "helm-chart-unpoller"
}

import {
  to = github_repository.helm_chart_zigbee2mqtt
  id = "helm-chart-zigbee2mqtt"
}

import {
  to = github_repository.homelab_inventory
  id = "homelab-inventory"
}

import {
  to = github_repository.template_helm_chart
  id = "template-helm-chart"
}

import {
  to = github_repository.template_homelab_category
  id = "template-homelab-category"
}

import {
  to = github_repository_vulnerability_alerts.ansible_role_k3s
  id = "ansible-role-k3s"
}

import {
  to = github_repository_vulnerability_alerts.ansible_role_linux_baseline
  id = "ansible-role-linux-baseline"
}

import {
  to = github_repository_vulnerability_alerts.ansible_role_longhorn_node
  id = "ansible-role-longhorn-node"
}

import {
  to = github_repository_vulnerability_alerts.ansible_role_raspberry_pi_baseline
  id = "ansible-role-raspberry-pi-baseline"
}

import {
  to = github_repository_vulnerability_alerts.ansible_role_ssh_hardening
  id = "ansible-role-ssh-hardening"
}

import {
  to = github_repository_vulnerability_alerts.ansible_role_ufw_firewall
  id = "ansible-role-ufw-firewall"
}

import {
  to = github_repository_vulnerability_alerts.ci_templates
  id = "ci-templates"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_audiobookshelf
  id = "helm-chart-audiobookshelf"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_bazarr
  id = "helm-chart-bazarr"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_bookshelf
  id = "helm-chart-bookshelf"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_calibre_web_automated
  id = "helm-chart-calibre-web-automated"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_cloudflared
  id = "helm-chart-cloudflared"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_esphome
  id = "helm-chart-esphome"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_flaresolverr
  id = "helm-chart-flaresolverr"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_ha_mcp
  id = "helm-chart-ha-mcp"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_home_assistant
  id = "helm-chart-home-assistant"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_kometa
  id = "helm-chart-kometa"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_komga
  id = "helm-chart-komga"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_lidarr
  id = "helm-chart-lidarr"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_matterjs_server
  id = "helm-chart-matterjs-server"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_mosquitto
  id = "helm-chart-mosquitto"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_music_assistant
  id = "helm-chart-music-assistant"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_mylar3
  id = "helm-chart-mylar3"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_nzbhydra2
  id = "helm-chart-nzbhydra2"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_phpmyadmin
  id = "helm-chart-phpmyadmin"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_plex
  id = "helm-chart-plex"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_prowlarr
  id = "helm-chart-prowlarr"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_radarr
  id = "helm-chart-radarr"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_recyclarr
  id = "helm-chart-recyclarr"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_romm
  id = "helm-chart-romm"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_sabnzbd
  id = "helm-chart-sabnzbd"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_sonarr
  id = "helm-chart-sonarr"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_tautulli
  id = "helm-chart-tautulli"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_tdarr
  id = "helm-chart-tdarr"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_tfc_agent
  id = "helm-chart-tfc-agent"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_transmission
  id = "helm-chart-transmission"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_tubearchivist
  id = "helm-chart-tubearchivist"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_unpackerr
  id = "helm-chart-unpackerr"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_unpoller
  id = "helm-chart-unpoller"
}

import {
  to = github_repository_vulnerability_alerts.helm_chart_zigbee2mqtt
  id = "helm-chart-zigbee2mqtt"
}

import {
  to = github_repository_vulnerability_alerts.homelab_inventory
  id = "homelab-inventory"
}

import {
  to = github_repository_vulnerability_alerts.template_helm_chart
  id = "template-helm-chart"
}

import {
  to = github_repository_vulnerability_alerts.template_homelab_category
  id = "template-homelab-category"
}

import {
  to = github_repository_pages.helm_chart_audiobookshelf
  id = "helm-chart-audiobookshelf"
}

import {
  to = github_repository_pages.helm_chart_bazarr
  id = "helm-chart-bazarr"
}

import {
  to = github_repository_pages.helm_chart_bookshelf
  id = "helm-chart-bookshelf"
}

import {
  to = github_repository_pages.helm_chart_calibre_web_automated
  id = "helm-chart-calibre-web-automated"
}

import {
  to = github_repository_pages.helm_chart_cloudflared
  id = "helm-chart-cloudflared"
}

import {
  to = github_repository_pages.helm_chart_esphome
  id = "helm-chart-esphome"
}

import {
  to = github_repository_pages.helm_chart_flaresolverr
  id = "helm-chart-flaresolverr"
}

import {
  to = github_repository_pages.helm_chart_ha_mcp
  id = "helm-chart-ha-mcp"
}

import {
  to = github_repository_pages.helm_chart_home_assistant
  id = "helm-chart-home-assistant"
}

import {
  to = github_repository_pages.helm_chart_kometa
  id = "helm-chart-kometa"
}

import {
  to = github_repository_pages.helm_chart_komga
  id = "helm-chart-komga"
}

import {
  to = github_repository_pages.helm_chart_lidarr
  id = "helm-chart-lidarr"
}

import {
  to = github_repository_pages.helm_chart_matterjs_server
  id = "helm-chart-matterjs-server"
}

import {
  to = github_repository_pages.helm_chart_mosquitto
  id = "helm-chart-mosquitto"
}

import {
  to = github_repository_pages.helm_chart_music_assistant
  id = "helm-chart-music-assistant"
}

import {
  to = github_repository_pages.helm_chart_mylar3
  id = "helm-chart-mylar3"
}

import {
  to = github_repository_pages.helm_chart_nzbhydra2
  id = "helm-chart-nzbhydra2"
}

import {
  to = github_repository_pages.helm_chart_phpmyadmin
  id = "helm-chart-phpmyadmin"
}

import {
  to = github_repository_pages.helm_chart_plex
  id = "helm-chart-plex"
}

import {
  to = github_repository_pages.helm_chart_prowlarr
  id = "helm-chart-prowlarr"
}

import {
  to = github_repository_pages.helm_chart_radarr
  id = "helm-chart-radarr"
}

import {
  to = github_repository_pages.helm_chart_recyclarr
  id = "helm-chart-recyclarr"
}

import {
  to = github_repository_pages.helm_chart_romm
  id = "helm-chart-romm"
}

import {
  to = github_repository_pages.helm_chart_sabnzbd
  id = "helm-chart-sabnzbd"
}

import {
  to = github_repository_pages.helm_chart_sonarr
  id = "helm-chart-sonarr"
}

import {
  to = github_repository_pages.helm_chart_tautulli
  id = "helm-chart-tautulli"
}

import {
  to = github_repository_pages.helm_chart_tdarr
  id = "helm-chart-tdarr"
}

import {
  to = github_repository_pages.helm_chart_tfc_agent
  id = "helm-chart-tfc-agent"
}

import {
  to = github_repository_pages.helm_chart_transmission
  id = "helm-chart-transmission"
}

import {
  to = github_repository_pages.helm_chart_tubearchivist
  id = "helm-chart-tubearchivist"
}

import {
  to = github_repository_pages.helm_chart_unpackerr
  id = "helm-chart-unpackerr"
}

import {
  to = github_repository_pages.helm_chart_unpoller
  id = "helm-chart-unpoller"
}

import {
  to = github_repository_pages.helm_chart_zigbee2mqtt
  id = "helm-chart-zigbee2mqtt"
}

import {
  to = github_actions_repository_permissions.template_helm_chart
  id = "template-helm-chart"
}

import {
  to = github_actions_repository_permissions.template_homelab_category
  id = "template-homelab-category"
}

import {
  to = github_repository_ruleset.ansible_role_k3s_main
  id = "ansible-role-k3s:${local.ruleset_ids["ansible-role-k3s"]}"
}

import {
  to = github_repository_ruleset.ansible_role_linux_baseline_main
  id = "ansible-role-linux-baseline:${local.ruleset_ids["ansible-role-linux-baseline"]}"
}

import {
  to = github_repository_ruleset.ansible_role_longhorn_node_main
  id = "ansible-role-longhorn-node:${local.ruleset_ids["ansible-role-longhorn-node"]}"
}

import {
  to = github_repository_ruleset.ansible_role_raspberry_pi_baseline_main
  id = "ansible-role-raspberry-pi-baseline:${local.ruleset_ids["ansible-role-raspberry-pi-baseline"]}"
}

import {
  to = github_repository_ruleset.ansible_role_ssh_hardening_main
  id = "ansible-role-ssh-hardening:${local.ruleset_ids["ansible-role-ssh-hardening"]}"
}

import {
  to = github_repository_ruleset.ansible_role_ufw_firewall_main
  id = "ansible-role-ufw-firewall:${local.ruleset_ids["ansible-role-ufw-firewall"]}"
}

import {
  to = github_repository_ruleset.ci_templates_main
  id = "ci-templates:${local.ruleset_ids["ci-templates"]}"
}

import {
  to = github_repository_ruleset.helm_chart_audiobookshelf_main
  id = "helm-chart-audiobookshelf:${local.ruleset_ids["helm-chart-audiobookshelf"]}"
}

import {
  to = github_repository_ruleset.helm_chart_bazarr_main
  id = "helm-chart-bazarr:${local.ruleset_ids["helm-chart-bazarr"]}"
}

import {
  to = github_repository_ruleset.helm_chart_bookshelf_main
  id = "helm-chart-bookshelf:${local.ruleset_ids["helm-chart-bookshelf"]}"
}

import {
  to = github_repository_ruleset.helm_chart_calibre_web_automated_main
  id = "helm-chart-calibre-web-automated:${local.ruleset_ids["helm-chart-calibre-web-automated"]}"
}

import {
  to = github_repository_ruleset.helm_chart_cloudflared_main
  id = "helm-chart-cloudflared:${local.ruleset_ids["helm-chart-cloudflared"]}"
}

import {
  to = github_repository_ruleset.helm_chart_esphome_main
  id = "helm-chart-esphome:${local.ruleset_ids["helm-chart-esphome"]}"
}

import {
  to = github_repository_ruleset.helm_chart_flaresolverr_main
  id = "helm-chart-flaresolverr:${local.ruleset_ids["helm-chart-flaresolverr"]}"
}

import {
  to = github_repository_ruleset.helm_chart_ha_mcp_main
  id = "helm-chart-ha-mcp:${local.ruleset_ids["helm-chart-ha-mcp"]}"
}

import {
  to = github_repository_ruleset.helm_chart_home_assistant_main
  id = "helm-chart-home-assistant:${local.ruleset_ids["helm-chart-home-assistant"]}"
}

import {
  to = github_repository_ruleset.helm_chart_kometa_main
  id = "helm-chart-kometa:${local.ruleset_ids["helm-chart-kometa"]}"
}

import {
  to = github_repository_ruleset.helm_chart_komga_main
  id = "helm-chart-komga:${local.ruleset_ids["helm-chart-komga"]}"
}

import {
  to = github_repository_ruleset.helm_chart_lidarr_main
  id = "helm-chart-lidarr:${local.ruleset_ids["helm-chart-lidarr"]}"
}

import {
  to = github_repository_ruleset.helm_chart_matterjs_server_main
  id = "helm-chart-matterjs-server:${local.ruleset_ids["helm-chart-matterjs-server"]}"
}

import {
  to = github_repository_ruleset.helm_chart_mosquitto_main
  id = "helm-chart-mosquitto:${local.ruleset_ids["helm-chart-mosquitto"]}"
}

import {
  to = github_repository_ruleset.helm_chart_music_assistant_main
  id = "helm-chart-music-assistant:${local.ruleset_ids["helm-chart-music-assistant"]}"
}

import {
  to = github_repository_ruleset.helm_chart_mylar3_main
  id = "helm-chart-mylar3:${local.ruleset_ids["helm-chart-mylar3"]}"
}

import {
  to = github_repository_ruleset.helm_chart_nzbhydra2_main
  id = "helm-chart-nzbhydra2:${local.ruleset_ids["helm-chart-nzbhydra2"]}"
}

import {
  to = github_repository_ruleset.helm_chart_phpmyadmin_main
  id = "helm-chart-phpmyadmin:${local.ruleset_ids["helm-chart-phpmyadmin"]}"
}

import {
  to = github_repository_ruleset.helm_chart_plex_main
  id = "helm-chart-plex:${local.ruleset_ids["helm-chart-plex"]}"
}

import {
  to = github_repository_ruleset.helm_chart_prowlarr_main
  id = "helm-chart-prowlarr:${local.ruleset_ids["helm-chart-prowlarr"]}"
}

import {
  to = github_repository_ruleset.helm_chart_radarr_main
  id = "helm-chart-radarr:${local.ruleset_ids["helm-chart-radarr"]}"
}

import {
  to = github_repository_ruleset.helm_chart_recyclarr_main
  id = "helm-chart-recyclarr:${local.ruleset_ids["helm-chart-recyclarr"]}"
}

import {
  to = github_repository_ruleset.helm_chart_romm_main
  id = "helm-chart-romm:${local.ruleset_ids["helm-chart-romm"]}"
}

import {
  to = github_repository_ruleset.helm_chart_sabnzbd_main
  id = "helm-chart-sabnzbd:${local.ruleset_ids["helm-chart-sabnzbd"]}"
}

import {
  to = github_repository_ruleset.helm_chart_sonarr_main
  id = "helm-chart-sonarr:${local.ruleset_ids["helm-chart-sonarr"]}"
}

import {
  to = github_repository_ruleset.helm_chart_tautulli_main
  id = "helm-chart-tautulli:${local.ruleset_ids["helm-chart-tautulli"]}"
}

import {
  to = github_repository_ruleset.helm_chart_tdarr_main
  id = "helm-chart-tdarr:${local.ruleset_ids["helm-chart-tdarr"]}"
}

import {
  to = github_repository_ruleset.helm_chart_tfc_agent_main
  id = "helm-chart-tfc-agent:${local.ruleset_ids["helm-chart-tfc-agent"]}"
}

import {
  to = github_repository_ruleset.helm_chart_transmission_main
  id = "helm-chart-transmission:${local.ruleset_ids["helm-chart-transmission"]}"
}

import {
  to = github_repository_ruleset.helm_chart_tubearchivist_main
  id = "helm-chart-tubearchivist:${local.ruleset_ids["helm-chart-tubearchivist"]}"
}

import {
  to = github_repository_ruleset.helm_chart_unpackerr_main
  id = "helm-chart-unpackerr:${local.ruleset_ids["helm-chart-unpackerr"]}"
}

import {
  to = github_repository_ruleset.helm_chart_unpoller_main
  id = "helm-chart-unpoller:${local.ruleset_ids["helm-chart-unpoller"]}"
}

import {
  to = github_repository_ruleset.helm_chart_zigbee2mqtt_main
  id = "helm-chart-zigbee2mqtt:${local.ruleset_ids["helm-chart-zigbee2mqtt"]}"
}

import {
  to = github_repository_ruleset.template_helm_chart_main
  id = "template-helm-chart:${local.ruleset_ids["template-helm-chart"]}"
}

import {
  to = github_repository_ruleset.template_homelab_category_main
  id = "template-homelab-category:${local.ruleset_ids["template-homelab-category"]}"
}

import {
  to = github_repository_deploy_key.ansible_role_k3s_release
  id = "ansible-role-k3s:${local.release_key_ids["ansible-role-k3s"]}"
}

import {
  to = github_repository_deploy_key.ansible_role_linux_baseline_release
  id = "ansible-role-linux-baseline:${local.release_key_ids["ansible-role-linux-baseline"]}"
}

import {
  to = github_repository_deploy_key.ansible_role_longhorn_node_release
  id = "ansible-role-longhorn-node:${local.release_key_ids["ansible-role-longhorn-node"]}"
}

import {
  to = github_repository_deploy_key.ansible_role_raspberry_pi_baseline_release
  id = "ansible-role-raspberry-pi-baseline:${local.release_key_ids["ansible-role-raspberry-pi-baseline"]}"
}

import {
  to = github_repository_deploy_key.ansible_role_ssh_hardening_release
  id = "ansible-role-ssh-hardening:${local.release_key_ids["ansible-role-ssh-hardening"]}"
}

import {
  to = github_repository_deploy_key.ansible_role_ufw_firewall_release
  id = "ansible-role-ufw-firewall:${local.release_key_ids["ansible-role-ufw-firewall"]}"
}

import {
  to = github_repository_deploy_key.ci_templates_release
  id = "ci-templates:${local.release_key_ids["ci-templates"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_audiobookshelf_release
  id = "helm-chart-audiobookshelf:${local.release_key_ids["helm-chart-audiobookshelf"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_bazarr_release
  id = "helm-chart-bazarr:${local.release_key_ids["helm-chart-bazarr"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_bookshelf_release
  id = "helm-chart-bookshelf:${local.release_key_ids["helm-chart-bookshelf"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_calibre_web_automated_release
  id = "helm-chart-calibre-web-automated:${local.release_key_ids["helm-chart-calibre-web-automated"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_cloudflared_release
  id = "helm-chart-cloudflared:${local.release_key_ids["helm-chart-cloudflared"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_esphome_release
  id = "helm-chart-esphome:${local.release_key_ids["helm-chart-esphome"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_flaresolverr_release
  id = "helm-chart-flaresolverr:${local.release_key_ids["helm-chart-flaresolverr"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_ha_mcp_release
  id = "helm-chart-ha-mcp:${local.release_key_ids["helm-chart-ha-mcp"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_home_assistant_release
  id = "helm-chart-home-assistant:${local.release_key_ids["helm-chart-home-assistant"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_kometa_release
  id = "helm-chart-kometa:${local.release_key_ids["helm-chart-kometa"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_komga_release
  id = "helm-chart-komga:${local.release_key_ids["helm-chart-komga"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_lidarr_release
  id = "helm-chart-lidarr:${local.release_key_ids["helm-chart-lidarr"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_matterjs_server_release
  id = "helm-chart-matterjs-server:${local.release_key_ids["helm-chart-matterjs-server"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_mosquitto_release
  id = "helm-chart-mosquitto:${local.release_key_ids["helm-chart-mosquitto"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_music_assistant_release
  id = "helm-chart-music-assistant:${local.release_key_ids["helm-chart-music-assistant"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_mylar3_release
  id = "helm-chart-mylar3:${local.release_key_ids["helm-chart-mylar3"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_nzbhydra2_release
  id = "helm-chart-nzbhydra2:${local.release_key_ids["helm-chart-nzbhydra2"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_phpmyadmin_release
  id = "helm-chart-phpmyadmin:${local.release_key_ids["helm-chart-phpmyadmin"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_plex_release
  id = "helm-chart-plex:${local.release_key_ids["helm-chart-plex"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_prowlarr_release
  id = "helm-chart-prowlarr:${local.release_key_ids["helm-chart-prowlarr"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_radarr_release
  id = "helm-chart-radarr:${local.release_key_ids["helm-chart-radarr"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_recyclarr_release
  id = "helm-chart-recyclarr:${local.release_key_ids["helm-chart-recyclarr"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_romm_release
  id = "helm-chart-romm:${local.release_key_ids["helm-chart-romm"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_sabnzbd_release
  id = "helm-chart-sabnzbd:${local.release_key_ids["helm-chart-sabnzbd"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_sonarr_release
  id = "helm-chart-sonarr:${local.release_key_ids["helm-chart-sonarr"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_tautulli_release
  id = "helm-chart-tautulli:${local.release_key_ids["helm-chart-tautulli"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_tdarr_release
  id = "helm-chart-tdarr:${local.release_key_ids["helm-chart-tdarr"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_tfc_agent_release
  id = "helm-chart-tfc-agent:${local.release_key_ids["helm-chart-tfc-agent"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_transmission_release
  id = "helm-chart-transmission:${local.release_key_ids["helm-chart-transmission"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_tubearchivist_release
  id = "helm-chart-tubearchivist:${local.release_key_ids["helm-chart-tubearchivist"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_unpackerr_release
  id = "helm-chart-unpackerr:${local.release_key_ids["helm-chart-unpackerr"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_unpoller_release
  id = "helm-chart-unpoller:${local.release_key_ids["helm-chart-unpoller"]}"
}

import {
  to = github_repository_deploy_key.helm_chart_zigbee2mqtt_release
  id = "helm-chart-zigbee2mqtt:${local.release_key_ids["helm-chart-zigbee2mqtt"]}"
}

import {
  to = github_actions_secret.ansible_role_k3s_release_key
  id = "ansible-role-k3s:${local.release_secret_name}"
}

import {
  to = github_actions_secret.ansible_role_linux_baseline_release_key
  id = "ansible-role-linux-baseline:${local.release_secret_name}"
}

import {
  to = github_actions_secret.ansible_role_longhorn_node_release_key
  id = "ansible-role-longhorn-node:${local.release_secret_name}"
}

import {
  to = github_actions_secret.ansible_role_raspberry_pi_baseline_release_key
  id = "ansible-role-raspberry-pi-baseline:${local.release_secret_name}"
}

import {
  to = github_actions_secret.ansible_role_ssh_hardening_release_key
  id = "ansible-role-ssh-hardening:${local.release_secret_name}"
}

import {
  to = github_actions_secret.ansible_role_ufw_firewall_release_key
  id = "ansible-role-ufw-firewall:${local.release_secret_name}"
}

import {
  to = github_actions_secret.ci_templates_release_key
  id = "ci-templates:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_audiobookshelf_release_key
  id = "helm-chart-audiobookshelf:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_bazarr_release_key
  id = "helm-chart-bazarr:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_bookshelf_release_key
  id = "helm-chart-bookshelf:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_calibre_web_automated_release_key
  id = "helm-chart-calibre-web-automated:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_cloudflared_release_key
  id = "helm-chart-cloudflared:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_esphome_release_key
  id = "helm-chart-esphome:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_flaresolverr_release_key
  id = "helm-chart-flaresolverr:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_ha_mcp_release_key
  id = "helm-chart-ha-mcp:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_home_assistant_release_key
  id = "helm-chart-home-assistant:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_kometa_release_key
  id = "helm-chart-kometa:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_komga_release_key
  id = "helm-chart-komga:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_lidarr_release_key
  id = "helm-chart-lidarr:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_matterjs_server_release_key
  id = "helm-chart-matterjs-server:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_mosquitto_release_key
  id = "helm-chart-mosquitto:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_music_assistant_release_key
  id = "helm-chart-music-assistant:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_mylar3_release_key
  id = "helm-chart-mylar3:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_nzbhydra2_release_key
  id = "helm-chart-nzbhydra2:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_phpmyadmin_release_key
  id = "helm-chart-phpmyadmin:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_plex_release_key
  id = "helm-chart-plex:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_prowlarr_release_key
  id = "helm-chart-prowlarr:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_radarr_release_key
  id = "helm-chart-radarr:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_recyclarr_release_key
  id = "helm-chart-recyclarr:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_romm_release_key
  id = "helm-chart-romm:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_sabnzbd_release_key
  id = "helm-chart-sabnzbd:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_sonarr_release_key
  id = "helm-chart-sonarr:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_tautulli_release_key
  id = "helm-chart-tautulli:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_tdarr_release_key
  id = "helm-chart-tdarr:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_tfc_agent_release_key
  id = "helm-chart-tfc-agent:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_transmission_release_key
  id = "helm-chart-transmission:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_tubearchivist_release_key
  id = "helm-chart-tubearchivist:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_unpackerr_release_key
  id = "helm-chart-unpackerr:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_unpoller_release_key
  id = "helm-chart-unpoller:${local.release_secret_name}"
}

import {
  to = github_actions_secret.helm_chart_zigbee2mqtt_release_key
  id = "helm-chart-zigbee2mqtt:${local.release_secret_name}"
}
