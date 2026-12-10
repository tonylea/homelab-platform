resource "unifi_port_forward" "plex-k3s" {
  name     = "Plex - Deadrobot"
  protocol = "tcp"

  wan = {
    port = "32400"
  }

  forward = {
    ip   = local.cluster_values["load-balancer-ips-plex"]
    port = "32400"
  }
}

resource "unifi_port_forward" "plex-macmini" {
  name     = "Plex - Mac Mini"
  protocol = "tcp"

  wan = {
    port = "32401"
  }

  forward = {
    ip   = local.cluster_values["hosts-mac-mini"]
    port = "32400"
  }
}
