resource "unifi_client" "home_assistant" {
  name     = "Home Assistant - k3s"
  mac      = local.iot_vlan_macs["home-assistant"]
  fixed_ip = local.iot_vlan_addresses["home-assistant"]
}
