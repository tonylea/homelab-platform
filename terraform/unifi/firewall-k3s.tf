data "unifi_firewall_zone" "internal" {
  name = "Internal"
}
resource "unifi_firewall_policy" "k3s_to_nfs" {
  name                 = "ALLOW k3s to NFS"
  action               = "ALLOW"
  protocol             = "tcp_udp"
  create_allow_respond = true

  source = {
    zone_id         = data.unifi_firewall_zone.internal.id
    matching_target = "NETWORK"
    network_ids     = [data.unifi_network.v30_k3s.id]
  }

  destination = {
    zone_id            = data.unifi_firewall_zone.internal.id
    matching_target    = "IP"
    ips                = [local.cluster_values["hosts-mac-mini"]]
    port               = "111,2049,20048"
    port_matching_type = "SPECIFIC"
  }
}

resource "unifi_firewall_policy" "v30_compute_services_to_mac_mini_m4_16_plex" {
  name                 = "ALLOW V30 Compute Services to mac-mini-m4-16 plex"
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
    matching_target    = "IP"
    ips                = [local.cluster_values["hosts-mac-mini"]]
    port               = "32400"
    port_matching_type = "SPECIFIC"
  }
}
