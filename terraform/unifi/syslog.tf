resource "unifi_setting" "site" {
  site = "default"

  syslog = {
    enabled          = true
    ip               = local.cluster_values["load-balancer-ips-vector-syslog"]
    port             = 514
    log_all_contents = true

    this_controller = {
      enabled = false
    }
  }
}
