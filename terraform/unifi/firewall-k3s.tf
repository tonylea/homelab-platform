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

resource "unifi_firewall_policy" "k3s_to_homelab_mac_ssh" {
  name                 = "ALLOW k3s to homelab Mac SSH for Semaphore's Ansible"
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
    port               = "22"
    port_matching_type = "SPECIFIC"
  }
}
