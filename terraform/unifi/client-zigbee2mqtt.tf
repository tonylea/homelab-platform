resource "unifi_client" "zigbee2mqtt" {
  name     = "Zigbee2MQTT"
  mac      = local.iot_vlan_macs["zigbee2mqtt"]
  fixed_ip = local.iot_vlan_addresses["zigbee2mqtt"]
}
