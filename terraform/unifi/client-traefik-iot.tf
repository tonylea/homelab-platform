resource "unifi_client" "traefik_iot" {
  name     = "Traefik IoT - k3s"
  mac      = local.iot_vlan_macs["traefik-iot"]
  fixed_ip = local.iot_vlan_addresses["traefik-iot"]
}
