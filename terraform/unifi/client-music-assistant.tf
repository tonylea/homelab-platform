resource "unifi_client" "music_assistant" {
  name     = "Music Assistant"
  mac      = local.iot_vlan_macs["music-assistant"]
  fixed_ip = local.iot_vlan_addresses["music-assistant"]
}
