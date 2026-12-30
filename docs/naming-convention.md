# Naming convention

These rules cover new names. An existing name that differs is left alone unless the user asks for the rename: renaming a Terraform label needs a `moved` block, and renaming a thing changes it in the live service.

## Terraform files

- `terraform/<service>`: named after the service or account it manages, such as `terraform/unifi`. Its Terrakube workspace has the same name.
- `<kind>-<thing>.tf`: one file per thing, in kebab-case, holding every resource that thing needs, such as `repo-helm-chart-plex.tf` or `client-home-assistant.tf`.
- `tests/<module>.tftest.hcl`: named after the module it tests.

## Terraform labels

A label is the thing's own name in snake_case, such as `helm_chart_plex`. It never repeats the resource type.

- `_<purpose>` is added where the name alone doesn't say what the resource is for, such as `helm_chart_plex_release` for the release deploy key.
- Resources that work together on one purpose share a label: the key pair and the deploy key made from it are both `helm_chart_plex_release`.
- A firewall policy is `<source>_to_<destination>`, with the purpose added where that pair has more than one, such as `k3s_to_homelab_mac_ssh`.
- A network is `v<VLAN ID>_<name>`, such as `v30_k3s`.

## UniFi names

- **Client:** the app's name as its own project writes it, such as `Zigbee2MQTT`. Where the app has instances in more than one place, it is `<app> - <location>`, such as `Home Assistant - k3s`.
- **Firewall policy:** `ALLOW <source> to <destination>`, or `DENY <source> to <destination>` for a policy that blocks, with the purpose added where that pair has more than one.
- **Network:** `V<VLAN ID> <what it carries>`, such as `V10 Trusted`.
