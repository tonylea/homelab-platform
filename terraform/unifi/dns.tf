locals {
  dns_record_names = {
    traefik        = "traefik.${local.internal_zone}"
    telemetry      = "telemetry.${local.internal_zone}"
    syslog         = "syslog.${local.internal_zone}"
    nfs            = "nfs.${local.internal_zone}"
    music          = "music.${local.internal_zone}"
    esphome        = "esphome.${local.internal_zone}"
    home_assistant = "homeassistant.${local.internal_zone}"
    ha_mcp         = "hamcp.${local.internal_zone}"
    matter         = "matter.${local.internal_zone}"
    mosquitto      = "mosquitto.${local.internal_zone}"
    zigbee2mqtt    = "zigbee2mqtt.${local.internal_zone}"
    iot            = "iot.${local.internal_zone}"
    printer        = "printer.${local.internal_zone}"
    unifi          = "unifi.${local.internal_zone}"
    ucg            = "ucg.internal.${local.infra_domain}"
  }
}

resource "unifi_dns_record" "traefik" {
  name        = local.dns_record_names["traefik"]
  record_type = "A"
  value       = local.cluster_values["load-balancer-ips-traefik-internal"]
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

resource "unifi_dns_record" "nfs" {
  name        = local.dns_record_names["nfs"]
  record_type = "CNAME"
  value       = local.cluster_values["hosts-mac-mini-name"]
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

resource "unifi_dns_record" "unifi" {
  name        = local.dns_record_names["unifi"]
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "ucg" {
  name        = local.dns_record_names["ucg"]
  record_type = "A"
  value       = local.cluster_values["unifi-gateway"]
}
