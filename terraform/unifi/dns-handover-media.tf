locals {
  external_dns_owner_id   = "k3s"
  external_dns_txt_prefix = "k8s.cname-"

  media_httproute_by_dns_record = {
    plex         = "plex"
    audiobooks   = "audiobookshelf"
    calibre      = "calibre-web-automated"
    komga        = "komga"
    seerr        = "seerr"
    tautulli     = "tautulli"
    tautulli2    = "tautulli-mac-mini"
    sonarr       = "sonarr"
    radarr       = "radarr"
    lidarr       = "lidarr"
    bookshelf    = "bookshelf"
    bazarr       = "bazarr"
    mylar1       = "mylar1"
    mylar2       = "mylar2"
    mylar3       = "mylar3"
    prowlarr     = "prowlarr"
    nzbhydra2    = "nzbhydra2"
    transmission = "transmission"
    sabnzbd      = "sabnzbd"
    unpackerr    = "unpackerr"
    youtube      = "tubearchivist"
    tdarr        = "tdarr"
  }

  media_ownership_labels = {
    for record, httproute in local.media_httproute_by_dns_record : record => join(",", [
      "heritage=external-dns",
      "external-dns/owner=${local.external_dns_owner_id}",
      "external-dns/resource=httproute/media/${httproute}",
    ])
  }
}

resource "unifi_dns_record" "media_external_dns_ownership" {
  for_each = local.media_ownership_labels

  name        = "${local.external_dns_txt_prefix}${local.dns_record_names[each.key]}"
  record_type = "TXT"
  value       = "\"${each.value}\""
}
