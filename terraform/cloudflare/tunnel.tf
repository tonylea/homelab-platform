locals {
  tunnel_name = "homelab"

  wildcard_record_name = "*.${local.base_domain}"

  tunnel_token_item_title = "cloudflare-tunnel-token"
}

data "cloudflare_zone" "app_domain" {
  filter = {
    name = local.base_domain
  }
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "homelab" {
  account_id = data.cloudflare_zone.app_domain.account.id
  name       = local.tunnel_name
  config_src = "cloudflare"
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "homelab" {
  account_id = data.cloudflare_zone.app_domain.account.id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.homelab.id

  config = {
    ingress = [
      {
        service = "http://traefik-external.ingress.svc.cluster.local:80"
      },
    ]
  }
}

resource "cloudflare_dns_record" "wildcard" {
  zone_id = data.cloudflare_zone.app_domain.id
  name    = local.wildcard_record_name
  type    = "CNAME"
  content = "${cloudflare_zero_trust_tunnel_cloudflared.homelab.id}.cfargotunnel.com"
  proxied = true
  ttl     = 1
}

data "cloudflare_zero_trust_tunnel_cloudflared_token" "homelab" {
  account_id = data.cloudflare_zone.app_domain.account.id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.homelab.id
}

resource "onepassword_item" "cloudflare_tunnel_token" {
  vault    = data.onepassword_vault.homelab.uuid
  title    = local.tunnel_token_item_title
  category = "password"
  password = data.cloudflare_zero_trust_tunnel_cloudflared_token.homelab.token
}
