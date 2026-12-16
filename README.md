# homelab-platform

The shared services of a home Kubernetes cluster, the Terraform for the accounts and network around it, and the Ansible that builds its machines.

Everything is deployed from the newest release tag: Argo CD syncs the charts in `helm/`, Terrakube plans the Terraform in `terraform/`, and Semaphore runs the plays in `ansible/playbooks/`.

- [Terraform](docs/terraform.md): how a change is applied, and what each file holds.
- [Naming convention](docs/naming-convention.md): names in Terraform and UniFi.
- [Terrakube runbook](docs/terrakube-runbook.md): adding a workspace, rotating secrets, restoring the database, upgrading, and troubleshooting.

## Terrakube seed script

`scripts/terrakube-seed.sh` creates what Terrakube needs before the `terrakube` workspace can run for the first time:

- the `homelab` organisation
- the `TERRAKUBE_ADMIN` team
- the "Plan, approve and apply" template
- the `homelab-platform` SSH key
- the `terrakube` workspace, with its variables

It prints the ID of each object, one `name=id` per line, for importing them into `terraform/terrakube`.

Run it only when Terrakube is built from nothing, before the first run of the `terrakube` workspace. A second run creates nothing new.

It reads four environment variables, and exits naming any that is missing:

- `TERRAKUBE_API_URL`: the address of Terrakube's API.
- `TERRAKUBE_TOKEN`: an admin API token. The script also sets it as the workspace's own token.
- `SEED_SSH_PRIVATE_KEY`: the repository's read deploy key, in OpenSSH format.
- `SEED_OP_SERVICE_ACCOUNT_TOKEN`: the 1Password service account token of the `terrakube` workspace.
