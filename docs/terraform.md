# Terraform

Each folder under `terraform/` is one root module, for one provider or account. A Terrakube workspace of the same name runs it, on Terraform 1.11.3. The exception is `terraform/hcp`, the base of an HCP Terraform organisation: it has no Terrakube workspace.

## How a change is applied

1. A pull request is merged to `main`. Nothing runs yet.
2. A merge that holds a `feat`, `fix`, `perf` or `revert` commit cuts a release. Any other merge waits for the next release, whichever merge cuts it.
3. Within about a minute of the release, `repo-poller` compares it with the commit of each workspace's last job, and starts a plan, at the release's commit, for each workspace whose folder changed.
4. The plan waits in Terrakube until a member of the team `TERRAKUBE_ADMIN` approves it. A plan with no changes finishes by itself.

A job started by hand in Terrakube's UI runs the head of `main`, not the release, so it can hold changes that no release holds yet. [The Terrakube runbook](terrakube-runbook.md) covers that, adding a workspace, and what to check when no plan starts.

## Files in a root module

- `versions.tf`: the `terraform` block, with the Terraform version and every provider pinned to an exact version. It has no `backend` or `cloud` block, because Terrakube supplies the backend. `terraform/hcp` is the one module with a `cloud` block.
- `.terraform.lock.hcl`: the provider checksums, committed.
- `variables.tf`: the input variables. Every root module takes `op_service_account_token`, an ephemeral, sensitive variable that Terrakube sets on that workspace alone.
- `providers.tf`: the provider blocks, and the 1Password items that hold their credentials.
- `cluster-values.tf`: the domains and cluster details, read from the 1Password item `cluster-values`. Only a module that needs them has it.
- `secrets.tf`: the other 1Password items, in a module that reads several.
- `<kind>-<name>.tf`: one file for each thing managed, such as `client-home-assistant.tf`, `repo-helm-chart-plex.tf` or `environment-k3s-cluster.tf`. A module with only a few resources groups them by subject instead, such as `tunnel.tf` or `dns.tf`.
- `modules/<name>/`: a child module.
- `tests/<name>.tftest.hcl`: the tests, one file for each child module.

Names follow [the naming convention](naming-convention.md).

## Secrets

- A secret is read with an `ephemeral` block and passed to a write-only argument (`*_wo`), so it is never saved in the state or a plan. Terraform writes it again only when its `*_wo_version` is raised.
- A value that is not secret, such as a cluster detail, is read with a `data` block.
- A 1Password item holds its custom fields inside a section. Provider 3.4.1 drops a custom field that sits outside one.

## Tests

CI runs `terraform test` on every root module that a pull request changes. Terraform's mocks cannot stand in for an `ephemeral` block, so a root module that reads a secret cannot be tested whole. Logic worth testing goes in a child module that takes the secret as a variable, and the test runs that module.

Test values are made up: `example.invalid` for a domain, 192.0.2.0/24 for an address, and an invented name for a host.
