locals {
  unifi_site_name = "default"
}

data "unifi_dns_record" "existing" {
  for_each = local.dns_record_names

  name = each.value
}

import {
  to = unifi_dns_record.traefik
  id = data.unifi_dns_record.existing["traefik"].id
}

import {
  to = unifi_dns_record.argo
  id = data.unifi_dns_record.existing["argo"].id
}

import {
  to = unifi_dns_record.longhorn
  id = data.unifi_dns_record.existing["longhorn"].id
}

import {
  to = unifi_dns_record.semaphore
  id = data.unifi_dns_record.existing["semaphore"].id
}

import {
  to = unifi_dns_record.grafana
  id = data.unifi_dns_record.existing["grafana"].id
}

import {
  to = unifi_dns_record.grafana_mcp
  id = data.unifi_dns_record.existing["grafana_mcp"].id
}

import {
  to = unifi_dns_record.prometheus
  id = data.unifi_dns_record.existing["prometheus"].id
}

import {
  to = unifi_dns_record.loki
  id = data.unifi_dns_record.existing["loki"].id
}

import {
  to = unifi_dns_record.alertmanager
  id = data.unifi_dns_record.existing["alertmanager"].id
}

import {
  to = unifi_dns_record.alloy_metrics
  id = data.unifi_dns_record.existing["alloy_metrics"].id
}

import {
  to = unifi_dns_record.alloy_events
  id = data.unifi_dns_record.existing["alloy_events"].id
}

import {
  to = unifi_dns_record.alloy_receiver
  id = data.unifi_dns_record.existing["alloy_receiver"].id
}

import {
  to = unifi_dns_record.telemetry
  id = data.unifi_dns_record.existing["telemetry"].id
}

import {
  to = unifi_dns_record.syslog
  id = data.unifi_dns_record.existing["syslog"].id
}

import {
  to = unifi_dns_record.blackbox
  id = data.unifi_dns_record.existing["blackbox"].id
}

import {
  to = unifi_dns_record.pushgateway
  id = data.unifi_dns_record.existing["pushgateway"].id
}

import {
  to = unifi_dns_record.plex
  id = data.unifi_dns_record.existing["plex"].id
}

import {
  to = unifi_dns_record.audiobooks
  id = data.unifi_dns_record.existing["audiobooks"].id
}

import {
  to = unifi_dns_record.calibre
  id = data.unifi_dns_record.existing["calibre"].id
}

import {
  to = unifi_dns_record.komga
  id = data.unifi_dns_record.existing["komga"].id
}

import {
  to = unifi_dns_record.seerr
  id = data.unifi_dns_record.existing["seerr"].id
}

import {
  to = unifi_dns_record.tautulli
  id = data.unifi_dns_record.existing["tautulli"].id
}

import {
  to = unifi_dns_record.tautulli2
  id = data.unifi_dns_record.existing["tautulli2"].id
}

import {
  to = unifi_dns_record.sonarr
  id = data.unifi_dns_record.existing["sonarr"].id
}

import {
  to = unifi_dns_record.radarr
  id = data.unifi_dns_record.existing["radarr"].id
}

import {
  to = unifi_dns_record.lidarr
  id = data.unifi_dns_record.existing["lidarr"].id
}

import {
  to = unifi_dns_record.bookshelf
  id = data.unifi_dns_record.existing["bookshelf"].id
}

import {
  to = unifi_dns_record.bazarr
  id = data.unifi_dns_record.existing["bazarr"].id
}

import {
  to = unifi_dns_record.mylar1
  id = data.unifi_dns_record.existing["mylar1"].id
}

import {
  to = unifi_dns_record.mylar2
  id = data.unifi_dns_record.existing["mylar2"].id
}

import {
  to = unifi_dns_record.mylar3
  id = data.unifi_dns_record.existing["mylar3"].id
}

import {
  to = unifi_dns_record.prowlarr
  id = data.unifi_dns_record.existing["prowlarr"].id
}

import {
  to = unifi_dns_record.nzbhydra2
  id = data.unifi_dns_record.existing["nzbhydra2"].id
}

import {
  to = unifi_dns_record.transmission
  id = data.unifi_dns_record.existing["transmission"].id
}

import {
  to = unifi_dns_record.sabnzbd
  id = data.unifi_dns_record.existing["sabnzbd"].id
}

import {
  to = unifi_dns_record.unpackerr
  id = data.unifi_dns_record.existing["unpackerr"].id
}

import {
  to = unifi_dns_record.youtube
  id = data.unifi_dns_record.existing["youtube"].id
}

import {
  to = unifi_dns_record.tdarr
  id = data.unifi_dns_record.existing["tdarr"].id
}

import {
  to = unifi_dns_record.music
  id = data.unifi_dns_record.existing["music"].id
}

import {
  to = unifi_dns_record.esphome
  id = data.unifi_dns_record.existing["esphome"].id
}

import {
  to = unifi_dns_record.home_assistant
  id = data.unifi_dns_record.existing["home_assistant"].id
}

import {
  to = unifi_dns_record.ha_mcp
  id = data.unifi_dns_record.existing["ha_mcp"].id
}

import {
  to = unifi_dns_record.matter
  id = data.unifi_dns_record.existing["matter"].id
}

import {
  to = unifi_dns_record.mosquitto
  id = data.unifi_dns_record.existing["mosquitto"].id
}

import {
  to = unifi_dns_record.zigbee2mqtt
  id = data.unifi_dns_record.existing["zigbee2mqtt"].id
}

import {
  to = unifi_dns_record.terrakube
  id = data.unifi_dns_record.existing["terrakube"].id
}

import {
  to = unifi_dns_record.terrakube_api
  id = data.unifi_dns_record.existing["terrakube_api"].id
}

import {
  to = unifi_dns_record.traefikexternal
  id = data.unifi_dns_record.existing["traefikexternal"].id
}

import {
  to = unifi_dns_record.traefikiot
  id = data.unifi_dns_record.existing["traefikiot"].id
}

import {
  to = unifi_dns_record.iot
  id = data.unifi_dns_record.existing["iot"].id
}

import {
  to = unifi_dns_record.printer
  id = data.unifi_dns_record.existing["printer"].id
}

import {
  to = unifi_dns_record.ucg
  id = data.unifi_dns_record.existing["ucg"].id
}

import {
  to = unifi_client.home_assistant
  id = local.iot_vlan_macs["home-assistant"]
}

import {
  to = unifi_client.matter_server
  id = local.iot_vlan_macs["matter-server"]
}

import {
  to = unifi_client.music_assistant
  id = local.iot_vlan_macs["music-assistant"]
}

import {
  to = unifi_client.traefik_iot
  id = local.iot_vlan_macs["traefik-iot"]
}

import {
  to = unifi_client.zigbee2mqtt
  id = local.iot_vlan_macs["zigbee2mqtt"]
}

import {
  to = unifi_setting.site
  id = local.unifi_site_name
}

import {
  to = unifi_port_forward.plex-k3s
  id = local.cluster_values["unifi-port-forward-plex-k3s-id"]
}

import {
  to = unifi_port_forward.plex-macmini
  id = local.cluster_values["unifi-port-forward-plex-macmini-id"]
}

import {
  to = unifi_firewall_policy.k3s_to_nfs
  id = local.cluster_values["unifi-firewall-policy-k3s-to-nfs-id"]
}

import {
  to = unifi_firewall_policy.v30_compute_services_to_mac_mini_m4_16_plex
  id = local.cluster_values["unifi-firewall-policy-v30-compute-services-to-mac-mini-m4-16-plex-id"]
}
