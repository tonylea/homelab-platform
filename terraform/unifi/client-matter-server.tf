resource "unifi_client" "matter_server" {
  name     = "Matter server"
  mac      = local.iot_vlan_macs["matter-server"]
  fixed_ip = local.iot_vlan_addresses["matter-server"]
}
