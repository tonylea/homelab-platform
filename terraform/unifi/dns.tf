locals {
  dns_record_names = {
    traefik         = "traefik.${local.internal_zone}"
    argo            = "argo.${local.internal_zone}"
    longhorn        = "longhorn.${local.internal_zone}"
    semaphore       = "semaphore.${local.internal_zone}"
    grafana         = "grafana.${local.internal_zone}"
    grafana_mcp     = "grafanamcp.${local.internal_zone}"
    prometheus      = "prometheus.${local.internal_zone}"
    loki            = "loki.${local.internal_zone}"
    alertmanager    = "alertmanager.${local.internal_zone}"
    alloy_metrics   = "alloy-metrics.${local.internal_zone}"
    alloy_events    = "alloy-events.${local.internal_zone}"
    alloy_receiver  = "alloy-receiver.${local.internal_zone}"
    telemetry       = "telemetry.${local.internal_zone}"
    syslog          = "syslog.${local.internal_zone}"
    blackbox        = "blackbox.${local.internal_zone}"
    pushgateway     = "pushgateway.${local.internal_zone}"
    plex            = "plex.${local.internal_zone}"
    audiobooks      = "audiobooks.${local.internal_zone}"
    calibre         = "calibre.${local.internal_zone}"
    komga           = "komga.${local.internal_zone}"
    seerr           = "seerr.${local.internal_zone}"
    tautulli        = "tautulli.${local.internal_zone}"
    tautulli2       = "tautulli2.${local.internal_zone}"
    sonarr          = "sonarr.${local.internal_zone}"
    radarr          = "radarr.${local.internal_zone}"
    lidarr          = "lidarr.${local.internal_zone}"
    bookshelf       = "bookshelf.${local.internal_zone}"
    bazarr          = "bazarr.${local.internal_zone}"
    mylar1          = "mylar1.${local.internal_zone}"
    mylar2          = "mylar2.${local.internal_zone}"
    mylar3          = "mylar3.${local.internal_zone}"
    prowlarr        = "prowlarr.${local.internal_zone}"
    nzbhydra2       = "nzbhydra2.${local.internal_zone}"
    transmission    = "transmission.${local.internal_zone}"
    sabnzbd         = "sabnzbd.${local.internal_zone}"
    unpackerr       = "unpackerr.${local.internal_zone}"
    youtube         = "youtube.${local.internal_zone}"
    tdarr           = "tdarr.${local.internal_zone}"
    music           = "music.${local.internal_zone}"
    esphome         = "esphome.${local.internal_zone}"
    home_assistant  = "homeassistant.${local.internal_zone}"
    ha_mcp          = "hamcp.${local.internal_zone}"
    matter          = "matter.${local.internal_zone}"
    mosquitto       = "mosquitto.${local.internal_zone}"
    zigbee2mqtt     = "zigbee2mqtt.${local.internal_zone}"
    terrakube       = "terrakube.${local.internal_zone}"
    terrakube_api   = "terrakube-api.${local.internal_zone}"
    traefikexternal = "traefikexternal.${local.internal_zone}"
    traefikiot      = "traefikiot.${local.internal_zone}"
    iot             = "iot.${local.internal_zone}"
    printer         = "printer.${local.internal_zone}"
    ucg             = "ucg.internal.${local.infra_domain}"
  }
}

resource "unifi_dns_record" "traefik" {
  name        = local.dns_record_names["traefik"]
  record_type = "A"
  value       = local.cluster_values["load-balancer-ips-traefik-internal"]
}

resource "unifi_dns_record" "argo" {
  name        = local.dns_record_names["argo"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "longhorn" {
  name        = local.dns_record_names["longhorn"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "semaphore" {
  name        = local.dns_record_names["semaphore"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "grafana" {
  name        = local.dns_record_names["grafana"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "grafana_mcp" {
  name        = local.dns_record_names["grafana_mcp"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "prometheus" {
  name        = local.dns_record_names["prometheus"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "loki" {
  name        = local.dns_record_names["loki"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "alertmanager" {
  name        = local.dns_record_names["alertmanager"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "alloy_metrics" {
  name        = local.dns_record_names["alloy_metrics"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "alloy_events" {
  name        = local.dns_record_names["alloy_events"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "alloy_receiver" {
  name        = local.dns_record_names["alloy_receiver"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "telemetry" {
  name        = local.dns_record_names["telemetry"]
  record_type = "A"
  value       = local.cluster_values["load-balancer-ips-alloy-gateway-external"]
}

resource "unifi_dns_record" "syslog" {
  name        = local.dns_record_names["syslog"]
  record_type = "A"
  value       = local.cluster_values["load-balancer-ips-vector-syslog"]
}

resource "unifi_dns_record" "blackbox" {
  name        = local.dns_record_names["blackbox"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "pushgateway" {
  name        = local.dns_record_names["pushgateway"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "plex" {
  name        = local.dns_record_names["plex"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "audiobooks" {
  name        = local.dns_record_names["audiobooks"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "calibre" {
  name        = local.dns_record_names["calibre"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "komga" {
  name        = local.dns_record_names["komga"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "seerr" {
  name        = local.dns_record_names["seerr"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "tautulli" {
  name        = local.dns_record_names["tautulli"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "tautulli2" {
  name        = local.dns_record_names["tautulli2"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "sonarr" {
  name        = local.dns_record_names["sonarr"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "radarr" {
  name        = local.dns_record_names["radarr"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "lidarr" {
  name        = local.dns_record_names["lidarr"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "bookshelf" {
  name        = local.dns_record_names["bookshelf"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "bazarr" {
  name        = local.dns_record_names["bazarr"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "mylar1" {
  name        = local.dns_record_names["mylar1"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "mylar2" {
  name        = local.dns_record_names["mylar2"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "mylar3" {
  name        = local.dns_record_names["mylar3"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "prowlarr" {
  name        = local.dns_record_names["prowlarr"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "nzbhydra2" {
  name        = local.dns_record_names["nzbhydra2"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "transmission" {
  name        = local.dns_record_names["transmission"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "sabnzbd" {
  name        = local.dns_record_names["sabnzbd"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "unpackerr" {
  name        = local.dns_record_names["unpackerr"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "youtube" {
  name        = local.dns_record_names["youtube"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "tdarr" {
  name        = local.dns_record_names["tdarr"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "music" {
  name        = local.dns_record_names["music"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "esphome" {
  name        = local.dns_record_names["esphome"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "home_assistant" {
  name        = local.dns_record_names["home_assistant"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "ha_mcp" {
  name        = local.dns_record_names["ha_mcp"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "matter" {
  name        = local.dns_record_names["matter"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "mosquitto" {
  name        = local.dns_record_names["mosquitto"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "zigbee2mqtt" {
  name        = local.dns_record_names["zigbee2mqtt"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "terrakube" {
  name        = local.dns_record_names["terrakube"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "terrakube_api" {
  name        = local.dns_record_names["terrakube_api"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "traefikexternal" {
  name        = local.dns_record_names["traefikexternal"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "traefikiot" {
  name        = local.dns_record_names["traefikiot"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "iot" {
  name        = local.dns_record_names["iot"]
  record_type = "A"
  value       = local.cluster_values["load-balancer-ips-traefik-iot"]
}

resource "unifi_dns_record" "printer" {
  name        = local.dns_record_names["printer"]
  record_type = "CNAME"
  value       = unifi_dns_record.iot.name
}

resource "unifi_dns_record" "ucg" {
  name        = local.dns_record_names["ucg"]
  record_type = "A"
  value       = local.cluster_values["unifi-gateway"]
}
