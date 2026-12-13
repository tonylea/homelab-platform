data "cloudflare_zero_trust_tunnel_cloudflared" "existing" {
  account_id = data.cloudflare_zone.app_domain.account.id

  filter = {
    name       = local.tunnel_name
    is_deleted = false
  }
}

data "cloudflare_dns_record" "existing" {
  for_each = local.tunnel_dns_record_names

  zone_id = data.cloudflare_zone.app_domain.id

  filter = {
    name = {
      exact = each.value
    }
    type = local.tunnel_dns_record_type
  }
}

data "onepassword_item" "existing_tunnel_token" {
  vault = data.onepassword_vault.homelab.uuid
  title = local.tunnel_token_item_title
}

import {
  to = cloudflare_zero_trust_tunnel_cloudflared.homelab
  id = "${data.cloudflare_zone.app_domain.account.id}/${data.cloudflare_zero_trust_tunnel_cloudflared.existing.id}"
}

import {
  to = cloudflare_zero_trust_tunnel_cloudflared_config.homelab
  id = "${data.cloudflare_zone.app_domain.account.id}/${data.cloudflare_zero_trust_tunnel_cloudflared.existing.id}"
}

import {
  to = cloudflare_dns_record.komga
  id = "${data.cloudflare_zone.app_domain.id}/${data.cloudflare_dns_record.existing["komga"].id}"
}

import {
  to = cloudflare_dns_record.seerr
  id = "${data.cloudflare_zone.app_domain.id}/${data.cloudflare_dns_record.existing["seerr"].id}"
}

import {
  to = onepassword_item.cloudflare_tunnel_token
  id = data.onepassword_item.existing_tunnel_token.id
}
