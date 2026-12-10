data "onepassword_item" "cluster_values" {
  vault = data.onepassword_vault.homelab.uuid
  title = "cluster-values"
}

locals {
  cluster_values = merge([
    for section in data.onepassword_item.cluster_values.section : {
      for field in section.field : field.label => field.value
    }
  ]...)

  base_domain   = local.cluster_values["base-domain"]
  infra_domain  = local.cluster_values["infra-domain"]
  internal_zone = "internal.${local.base_domain}"

  iot_vlan_clients = [
    "music-assistant",
    "matter-server",
    "zigbee2mqtt",
    "home-assistant",
    "traefik-iot",
  ]

  iot_vlan_addresses = {
    for client in local.iot_vlan_clients : client => local.cluster_values["iot-vlan-addresses-${client}"]
  }

  iot_vlan_macs = {
    for client, address in local.iot_vlan_addresses : client => format(
      "02:00:%02x:%02x:%02x:%02x",
      [for octet in split(".", address) : tonumber(octet)]...
    )
  }
}
