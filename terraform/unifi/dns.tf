resource "unifi_dns_record" "traefik" {
  name        = "traefik.${local.internal_zone}"
  record_type = "A"
  value       = local.cluster_values["load-balancer-ips-traefik-internal"]
}

resource "unifi_dns_record" "argo" {
  name        = "argo.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "longhorn" {
  name        = "longhorn.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "semaphore" {
  name        = "semaphore.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "grafana" {
  name        = "grafana.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "grafana_mcp" {
  name        = "grafanamcp.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "prometheus" {
  name        = "prometheus.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "loki" {
  name        = "loki.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "alertmanager" {
  name        = "alertmanager.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "alloy_metrics" {
  name        = "alloy-metrics.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "alloy_events" {
  name        = "alloy-events.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "alloy_receiver" {
  name        = "alloy-receiver.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "telemetry" {
  name        = "telemetry.${local.internal_zone}"
  record_type = "A"
  value       = local.cluster_values["load-balancer-ips-alloy-gateway-external"]
}

resource "unifi_dns_record" "syslog" {
  name        = "syslog.${local.internal_zone}"
  record_type = "A"
  value       = local.cluster_values["load-balancer-ips-vector-syslog"]
}

resource "unifi_dns_record" "blackbox" {
  name        = "blackbox.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "pushgateway" {
  name        = "pushgateway.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "plex" {
  name        = "plex.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "audiobooks" {
  name        = "audiobooks.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "calibre" {
  name        = "calibre.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "komga" {
  name        = "komga.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "seerr" {
  name        = "seerr.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "tautulli" {
  name        = "tautulli.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "tautulli2" {
  name        = "tautulli2.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "sonarr" {
  name        = "sonarr.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "radarr" {
  name        = "radarr.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "lidarr" {
  name        = "lidarr.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "bookshelf" {
  name        = "bookshelf.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "bazarr" {
  name        = "bazarr.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "mylar1" {
  name        = "mylar1.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "mylar2" {
  name        = "mylar2.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "mylar3" {
  name        = "mylar3.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "prowlarr" {
  name        = "prowlarr.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "nzbhydra2" {
  name        = "nzbhydra2.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "transmission" {
  name        = "transmission.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "sabnzbd" {
  name        = "sabnzbd.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "unpackerr" {
  name        = "unpackerr.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "youtube" {
  name        = "youtube.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "tdarr" {
  name        = "tdarr.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "music" {
  name        = "music.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "esphome" {
  name        = "esphome.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "home_assistant" {
  name        = "homeassistant.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "ha_mcp" {
  name        = "hamcp.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "matter" {
  name        = "matter.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "mosquitto" {
  name        = "mosquitto.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "zigbee2mqtt" {
  name        = "zigbee2mqtt.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "terrakube" {
  name        = "terrakube.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "terrakube_api" {
  name        = "terrakube-api.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "traefikexternal" {
  name        = "traefikexternal.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "traefikiot" {
  name        = "traefikiot.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "iot" {
  name        = "iot.${local.internal_zone}"
  record_type = "A"
  value       = local.cluster_values["load-balancer-ips-traefik-iot"]
}

resource "unifi_dns_record" "printer" {
  name        = "printer.${local.internal_zone}"
  record_type = "CNAME"
  value       = unifi_dns_record.iot.name
}

resource "unifi_dns_record" "ucg" {
  name        = "ucg.internal.${local.infra_domain}"
  record_type = "A"
  value       = local.cluster_values["unifi-gateway"]
}
