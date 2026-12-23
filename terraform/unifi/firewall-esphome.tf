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

resource "unifi_firewall_policy" "k3s_to_iot_ping" {
  name                 = "ALLOW k3s to ping IoT"
  action               = "ALLOW"
  protocol             = "icmp"
  create_allow_respond = false

  source = {
    zone_id         = data.unifi_firewall_zone.internal.id
    matching_target = "NETWORK"
    network_ids     = [data.unifi_network.v30_k3s.id]
  }

  destination = {
    zone_id         = data.unifi_firewall_zone.internal.id
    matching_target = "NETWORK"
    network_ids     = [data.unifi_network.v50_iot.id]
  }
}

resource "unifi_firewall_policy" "iot_to_k3s_ping_replies" {
  name                  = "ALLOW IoT ping replies to k3s"
  action                = "ALLOW"
  protocol              = "icmp"
  create_allow_respond  = false
  connection_state_type = "RESPOND_ONLY"

  source = {
    zone_id         = data.unifi_firewall_zone.internal.id
    matching_target = "NETWORK"
    network_ids     = [data.unifi_network.v50_iot.id]
  }

  destination = {
    zone_id         = data.unifi_firewall_zone.internal.id
    matching_target = "NETWORK"
    network_ids     = [data.unifi_network.v30_k3s.id]
  }
}
