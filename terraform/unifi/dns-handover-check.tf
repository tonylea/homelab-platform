locals {
  handover_check_label    = "handover-check"
  external_dns_owner_id   = "k3s"
  external_dns_txt_prefix = "k8s.cname-"

  handover_check_name       = "${local.handover_check_label}.${local.internal_zone}"
  handover_check_owner_name = "${local.external_dns_txt_prefix}${local.handover_check_name}"

  handover_check_ownership_labels = join(",", [
    "heritage=external-dns",
    "external-dns/owner=${local.external_dns_owner_id}",
    "external-dns/resource=httproute/${local.handover_check_label}/${local.handover_check_label}",
  ])
  handover_check_owner_value = "\"${local.handover_check_ownership_labels}\""
}

resource "unifi_dns_record" "handover_check" {
  name        = local.handover_check_name
  record_type = "CNAME"
  value       = unifi_dns_record.traefik.name
}

resource "unifi_dns_record" "handover_check_owner" {
  name        = local.handover_check_owner_name
  record_type = "TXT"
  value       = local.handover_check_owner_value
}
