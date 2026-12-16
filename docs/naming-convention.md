# Naming convention

## Terraform

- **A resource** is labelled with the name of the thing it manages, in snake_case, followed by `_<purpose>` when that thing has more than one resource of the kind: `unifi_client.home_assistant`, `unifi_firewall_policy.k3s_to_nfs`, `github_repository_deploy_key.helm_chart_plex_release`.
- **A 1Password item** is labelled with its title in snake_case: the item `cluster-values` is `data.onepassword_item.cluster_values`.
- **A resource made once for each entry of a list** is labelled with the kind of thing it makes: `terrakube_workspace_vcs.workspace`, `aws_s3_bucket.bucket`.
- **A root module's folder** is named after its provider or account, and its Terrakube workspace has the same name.
- **A file** is named `<kind>-<name>.tf` in kebab-case, where the kind is a short word for the resource: `client-`, `repo-`, `environment-`, `network-`.
- **Something made for a play** is named after the play, which is named after its job and never after a host: `k3s-cluster`, `homelab-mac`.

## UniFi

- **A client** has the app's name, written as the app writes it: `Music Assistant`, `Zigbee2MQTT`. When another client could have the same name, a hyphen and what sets it apart follow: `Home Assistant - k3s`.
- **A firewall policy** is named `<ACTION> <source> to <destination>`, followed by the service or purpose when the destination alone doesn't say it: `ALLOW k3s to NFS`.
- **A network** is named `V<VLAN ID> <purpose>`: `V10 Trusted`. Networks are made in UniFi's UI and only looked up by Terraform, in a file named `network-v<VLAN ID>-<name>.tf`.
- **A DNS record** for a web UI in this repo takes its name from the host name of the app's HTTPRoute, and external-dns writes it. `terraform/unifi` declares only records that no route in this repo gives, each labelled with the first part of its name.
