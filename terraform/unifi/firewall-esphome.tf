resource "unifi_firewall_policy" "k3s_to_esphome_devices" {
  name                 = "ALLOW k3s to ESPHome devices on IoT"
  action               = "ALLOW"
  protocol             = "tcp"
  create_allow_respond = true

  source = {
    zone_id         = data.unifi_firewall_zone.internal.id
    matching_target = "NETWORK"
    network_ids     = [data.unifi_network.v30_k3s.id]
  }

  destination = {
    zone_id            = data.unifi_firewall_zone.internal.id
    matching_target    = "NETWORK"
    network_ids        = [data.unifi_network.v50_iot.id]
    port               = "3232,6053"
    port_matching_type = "SPECIFIC"
  }
}
